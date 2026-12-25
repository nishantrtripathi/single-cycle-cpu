"""Produce a cycle trace for the v1 single-cycle core using only Python 3."""
import sys
from pathlib import Path

MASK = 0xffffffff
HALT = 0x63


def signed(value, bits):
    sign = 1 << (bits - 1)
    return (value ^ sign) - sign


def simulate(words):
    regs, memory, trace = [0] * 32, {}, []
    read_back = set()
    pc = 0
    for cycle in range(10000):
        if pc % 4 or not 0 <= pc // 4 < len(words):
            raise ValueError(f"invalid PC {pc:#x}")
        ins = words[pc // 4]
        op, rd, f3 = ins & 127, (ins >> 7) & 31, (ins >> 12) & 7
        a, b = regs[(ins >> 15) & 31], regs[(ins >> 20) & 31]
        high = ins >> 25
        imm = signed(ins >> 20, 12)
        target, result = pc + 4, None
        if op in (0x33, 0x13):
            if op == 0x13:
                b = imm & MASK
                high = 0
            ops = {0: a+b, 4: a^b, 6: a|b, 7: a&b}
            if op == 0x33:
                ops.update({1: a << (b & 31), 2: int(signed(a, 32) < signed(b, 32)),
                            5: a >> (b & 31), 0x100: a-b})
            result = ops.get((high << 3) | f3)
            if result is None:
                raise ValueError(f"unsupported ALU instruction {ins:08x}")
        elif op in (3, 0x23) and f3 == 2:
            offset = imm if op == 3 else signed((high << 5) | rd, 12)
            addr = (a + offset) & MASK
            if addr % 4 or addr >= 1024:
                raise ValueError(f"invalid data address {addr:#x}")
            if op == 3:
                result = memory.get(addr, 0)
                if rd:
                    read_back.add(addr)
            else:
                memory[addr] = b
                read_back.discard(addr)
        elif op == 0x63 and f3 in (0, 1):
            if (a == b) == (f3 == 0):
                offset = ((ins >> 31) << 12) | ((rd & 1) << 11)
                offset |= ((high & 63) << 5) | (rd & 30)
                target = pc + signed(offset, 13)
        else:
            raise ValueError(f"unsupported instruction {ins:08x}")
        dest = rd if result is not None else 0
        if dest:
            regs[dest] = result & MASK
        trace.append(f"{pc:08x} {ins:08x} {dest:02x} {regs[dest]:08x}")
        if ins == HALT:
            trace.append(trace[-1])
            return regs, memory, read_back, trace
        pc = target
    raise ValueError("halt timeout")


def generate(name):
    words = [int(w, 16) for w in Path(f"programs/hex/{name}.hex").read_text().split()]
    if not 1 <= len(words) <= 256 or any(not 0 <= w <= MASK for w in words):
        raise ValueError("invalid ROM image")
    regs, memory, read_back, trace = simulate(words)
    checks = 0
    for line in Path(f"programs/expected/{name}.txt").read_text().splitlines():
        fields = line.partition("#")[0].split()
        if not fields:
            continue
        if fields[0] == "mem":
            _, address, value = fields
            addr = int(address, 0)
            if addr not in read_back:
                raise ValueError(f"add LW to a nonzero register after final store at {address}")
            actual = memory.get(addr, 0)
        else:
            reg, value = fields
            if reg not in {f"x{i}" for i in range(32)}:
                raise ValueError(reg)
            actual = regs[int(reg[1:])]
        if actual != int(value, 0):
            raise ValueError(f"{name}: expected {line}, got {actual:#x}")
        checks += 1
    if not checks:
        raise ValueError("no expected state")
    Path("build").mkdir(exist_ok=True)
    Path(f"build/{name}.trace").write_text("\n".join(trace) + "\n")
    print(f"{name}: reference matched {checks} checks, {len(trace)} cycles including halt")


if __name__ == "__main__":
    for program in sys.argv[1:]:
        generate(program)
