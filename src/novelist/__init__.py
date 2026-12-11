import logfire


def main() -> None:
    logfire.configure(
        service_name="novelist-cli",
        send_to_logfire="if-token-present",
        console=False,
    )
    with logfire.span("novelist.greet"):
        print("Hello from novelist!")
