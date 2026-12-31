use std::hint::black_box;

// Operand classes for one instruction of a tiny assembly listing.
const REGISTER: u32 = 0x100; // plus the length of the register name
const FAR_JUMP: u32 = 16;
const ABSOLUTE: u32 = 0;

// Why no operand class could be given.
const NO_OPERAND: u8 = 42;
const IMM_TOO_BIG: u8 = 13;
const UNKNOWN_OPERAND: u8 = 49;
const NOT_FOUND: u8 = 61;

/// Find the first instruction called `mnemonic` in a ';'-separated listing
/// and classify its operand: a decimal immediate, a %register, or one of the
/// keywords "far" and "abs".
#[no_mangle]
#[inline(never)]
pub fn operand_class(listing: &str, mnemonic: &str) -> Result<u32, u8> {
    for insn in listing.split(';') {
        let insn = insn.trim();
        if insn.is_empty() {
            continue;
        }
        let (name, operand) = insn.split_once(' ').ok_or(NO_OPERAND)?;
        if name != mnemonic {
            continue;
        }
        let operand = operand.trim();
        return match operand.as_bytes().first() {
            Some(b'0'..=b'9') => operand.parse::<u32>().map_err(|_| IMM_TOO_BIG),
            Some(b'%') => Ok(REGISTER + operand.len() as u32),
            Some(b'f') if operand == "far" => Ok(FAR_JUMP),
            Some(b'a') if operand == "abs" => Ok(ABSOLUTE),
            _ => Err(UNKNOWN_OPERAND),
        };
    }
    Err(NOT_FOUND)
}

fn main() {
    let listing = "inc %eax; cmp 7; jne 4294967296; jmp far; call abs; push [sp]; ret; int 3";
    for mnemonic in ["inc", "cmp", "jne", "jmp", "call", "push", "int", "hlt"] {
        let class = operand_class(black_box(listing), black_box(mnemonic));
        println!("{mnemonic:>4}: {class:?}");
    }
}
