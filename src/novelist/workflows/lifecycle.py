"""A job's life around its work: start under a lease, finish, or fail with a stable code.

``begin`` is deliberately not a step. A restarted workflow runs it again and gets a newer fence,
which is what makes a stale holder's late write refused.
"""

from __future__ import annotations

from novelist.application.ports import JobStateError, LeaseLostError
from novelist.application.spend import BudgetExceededError
from novelist.application.telemetry import span
from novelist.domain.documents import ExportFormat
from novelist.domain.jobs import JobStatus, Lease
from novelist.workflows.export import run_export
from novelist.workflows.generate import GenerateParams, GenerationStoppedError, run_generate
from novelist.workflows.repair import propose_repairs
from novelist.workflows.revise import revise_scene
from novelist.workflows.services import Gates, Services, Steps
from novelist.workflows.setup import SetupParams, SetupRejectedError, run_setup

# Only a queued job starts. A paused or waiting job whose workflow is recovered after a restart
# keeps its status until the person it waits for answers; a resume queues the job again first.
_STARTABLE = {JobStatus.QUEUED}


async def begin(services: Services, job_id: str, owner: str) -> Lease:
    """Mark the job running and take its lease. Raises ``JobStateError`` for a finished job."""
    async with services.uow() as uow:
        job = await uow.jobs.get(job_id)
        if job.status in _STARTABLE:
            await uow.jobs.transition(job_id, JobStatus.RUNNING)
        lease = await uow.jobs.acquire_lease(
            job_id, owner, ttl_seconds=services.config.lease_ttl_seconds
        )
        await uow.jobs.set_workflow(job_id, owner)
        await uow.commit()
    return lease


async def _finish(
    services: Services, job_id: str, status: JobStatus, code: str | None = None
) -> None:
    async with services.uow() as uow:
        await uow.jobs.transition(job_id, status, error_code=code)
        await uow.commit()


def _code(error: BaseException) -> str:
    return getattr(error, "code", None) or "internal.error"


async def run_setup_job(
    services: Services,
    steps: Steps,
    gates: Gates,
    *,
    job_id: str,
    novel_id: str,
    owner: str,
    params: SetupParams,
) -> None:
    try:
        with span("job.setup", job_id=job_id, novel_id=novel_id):
            await begin(services, job_id, owner)
            await run_setup(services, steps, gates, job_id=job_id, novel_id=novel_id, params=params)
        await _finish(services, job_id, JobStatus.SUCCEEDED)
    except (LeaseLostError, JobStateError):
        return  # cancelled or superseded: another party owns the job's status now
    except BudgetExceededError:
        return  # the job stays paused for budget until a person raises the cap
    except SetupRejectedError as error:
        await _finish(services, job_id, JobStatus.CANCELLED)
        raise error from None
    except Exception as error:
        await _finish(services, job_id, JobStatus.FAILED, _code(error))
        raise


async def run_generate_job(
    services: Services,
    steps: Steps,
    gates: Gates,
    *,
    job_id: str,
    novel_id: str,
    owner: str,
    params: GenerateParams,
) -> None:
    try:
        with span("job.generate", job_id=job_id, novel_id=novel_id):
            lease = await begin(services, job_id, owner)
            await run_generate(
                services, steps, gates, job_id=job_id, lease=lease, novel_id=novel_id, params=params
            )
        async with services.uow() as uow:
            status = (await uow.jobs.get(job_id)).status
        if status is JobStatus.RUNNING:
            await _finish(services, job_id, JobStatus.SUCCEEDED)
    except (LeaseLostError, JobStateError):
        return
    except BudgetExceededError:
        return
    except GenerationStoppedError:
        await _finish(services, job_id, JobStatus.CANCELLED)
        return
    except Exception as error:
        await _finish(services, job_id, JobStatus.FAILED, _code(error))
        raise


async def run_revise_job(
    services: Services,
    steps: Steps,
    gates: Gates,
    *,
    job_id: str,
    novel_id: str,
    owner: str,
    scene_id: str,
    branch_id: str | None = None,
) -> None:
    try:
        with span("job.revise", job_id=job_id, novel_id=novel_id):
            lease = await begin(services, job_id, owner)
            await revise_scene(
                services,
                steps,
                gates,
                job_id=job_id,
                lease=lease,
                novel_id=novel_id,
                scene_id=scene_id,
            )
        async with services.uow() as uow:
            status = (await uow.jobs.get(job_id)).status
        if status is JobStatus.RUNNING:
            await _finish(services, job_id, JobStatus.SUCCEEDED)
    except (LeaseLostError, JobStateError):
        return
    except BudgetExceededError:
        return
    except Exception as error:
        await _finish(services, job_id, JobStatus.FAILED, _code(error))
        raise


async def run_repair_job(
    services: Services,
    steps: Steps,
    gates: Gates,
    *,
    job_id: str,
    novel_id: str,
    owner: str,
    scene_ids: tuple[str, ...] | None,
    branch_id: str | None = None,
) -> None:
    try:
        with span("job.repair", job_id=job_id, novel_id=novel_id):
            lease = await begin(services, job_id, owner)
            await propose_repairs(
                services,
                steps,
                gates,
                job_id=job_id,
                lease=lease,
                novel_id=novel_id,
                scene_ids=scene_ids,
                branch_id=branch_id,
            )
        async with services.uow() as uow:
            status = (await uow.jobs.get(job_id)).status
        if status is JobStatus.RUNNING:
            await _finish(services, job_id, JobStatus.SUCCEEDED)
    except (LeaseLostError, JobStateError):
        return
    except BudgetExceededError:
        return
    except Exception as error:
        await _finish(services, job_id, JobStatus.FAILED, _code(error))
        raise


async def run_export_job(
    services: Services,
    steps: Steps,
    *,
    job_id: str,
    novel_id: str,
    owner: str,
    fmt: ExportFormat,
    branch_id: str | None = None,
) -> None:
    try:
        with span("job.export", job_id=job_id, novel_id=novel_id):
            lease = await begin(services, job_id, owner)
            await run_export(
                services,
                steps,
                job_id=job_id,
                lease=lease,
                novel_id=novel_id,
                fmt=fmt,
                branch_id=branch_id,
            )
        async with services.uow() as uow:
            status = (await uow.jobs.get(job_id)).status
        if status is JobStatus.RUNNING:
            await _finish(services, job_id, JobStatus.SUCCEEDED)
    except (LeaseLostError, JobStateError):
        return
    except Exception as error:
        await _finish(services, job_id, JobStatus.FAILED, _code(error))
        raise
