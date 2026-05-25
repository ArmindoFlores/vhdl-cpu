def to_binary(n: int) -> str:
    return f"{n:>08b}"

def rom() -> bytes:
    return b"\n".join([
        to_binary(addr*2).encode() for addr in range(2**4)
    ])
