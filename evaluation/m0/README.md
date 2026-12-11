# M0 writing evaluation

Run from the repository root with Python 3.12 or newer.

```sh
python3 evaluation/m0/run.py prepare eval-runs/pilot
python3 -m unittest discover -s tests
```

The fixture set contains six original briefs per language across mystery, family drama, and speculative fiction. Each has a writing constraint and an edit to an earlier event. Fixtures cover injury, restricted knowledge, beliefs, flashbacks, unresolved events, and delayed payoffs. The harness uses no network and creates its run directory once.

## Matched generation

Before any paid calls, record the approved USD ceiling, exact provider and model snapshot, parameter settings, rate snapshot, context and output caps, and run seed. Use the same model and drafting limits for both arms within a comparison. Repeat with another cost tier after the within-model comparison. Record every attempt, including retries and failed calls, with tokens, latency, price, outcome, and any unsettled cost. Stop before dispatch if the attempt's upper estimate would exceed the approved remaining ceiling.

1. **Direct.** Submit the direct prompt for each brief in a fresh context.
2. **Structured.** Submit the plan prompt, then the draft prompt plus the plan, then the review prompt plus the draft. Allow one targeted rewrite when the review cites a concrete issue. Record every intermediate artifact privately.
3. For both arms, submit the impact prompt with final prose. Do this after drafting so the requested revision cannot leak into the scene. Preserve cited evidence and false alarms.
4. For the long-range extension, insert the early event into a numbered chronology and add at least 30 intervening scenes with a mix of relevant and unrelated details. Reuse the same source material across arms. Compare bounded entity and chronology lookup with a direct recent-history packet under the same input budget. Annotate the expected affected and unrelated passages before generation. Report this extension separately from the core scene pilot.

Copy `outputs-template.json` to `outputs.json` and fill the paired results with final prose, impact assessments, and settled charges. Use null when any charge for the arm is unsettled. Keep the run metadata and receipts with the private run files. The harness does not itself enforce or authorize provider spending.

## Blinded editorial review

```sh
python3 evaluation/m0/run.py blind eval-runs/pilot --seed 19
```

Send only `review.json` and each reviewer's rows from `ratings-template.json` to two fluent independent reviewers per language. Keep `private-key.json` and all receipts with the coordinator. Reviewers score each item before comparing the two samples.

| Dimension | Evidence to look for |
|---|---|
| Voice | Distinctive diction and stable narrative perspective |
| Dialogue | Character-specific speech, natural idiom, and subtext |
| Pacing | Purposeful beat progression and effective transitions |
| Emotion | Believable emotional movement conveyed through action and detail |
| Prose | Clarity, rhythm, precision, and language-appropriate usage |
| Brief | Fulfillment of intent, constraints, tone, and language |

Apply the same scale to each dimension. **1** fails substantially, **2** needs extensive revision, **3** works with meaningful revision, **4** needs light editing, and **5** reads as finished. A critical defect is a violation that makes the scene unusable without a rewrite, such as an unauthorized reveal or reversal of an established irreversible event. Cite evidence and use the continuity and impact notes for each affected or incorrectly flagged passage. Record a pairwise preference or tie separately.

Combine the returned rows in `ratings.json` and run:

```sh
python3 evaluation/m0/run.py score eval-runs/pilot
```

Report medians, disagreement, defect types, preferences, and settled and unsettled charges per language and arm. For the annotated long-range extension, report precision and recall of affected-passage detection. Select the lowest-cost configuration that reaches a median of at least 4 per dimension per language and has no recurring critical defect. Show the exact scores, sample counts, length, and cost assumptions. Expand the pilot when a close result would affect the decision. Publish only permission-cleared material and aggregate outcomes.

## Evaluation status

The offline mechanics are tested with synthetic outputs. Real generation, reviewer scores, and model selection await an authorized spending ceiling and two fluent reviewers for each language.
