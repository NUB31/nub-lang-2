package main

Type :: enum {
    U8, U16, U32, U64,
    I8, I16, I32, I64,
    F32, F64,
    Bool,
}

Temp :: struct {
    name: string,
    type: Type,
}

Constant :: union {
    u8, u16, u32, u64,
    i8, i16, i32, i64,
    f32, f64,
    bool,
}

Operand :: union {
    Temp,
    Constant,
}

o_tmp :: proc(name: string, type: Type) -> Temp {
    return { name = name, type = type}
}

o_u8 :: proc(num: u8) -> Constant {
    return num
}

o_u16 :: proc(num: u16) -> Constant {
    return num
}

o_u32 :: proc(num: u32) -> Constant {
    return num
}

o_u64 :: proc(num: u64) -> Constant {
    return num
}

o_i8 :: proc(num: i8) -> Constant {
    return num
}

o_i16 :: proc(num: i16) -> Constant {
    return num
}

o_i32 :: proc(num: i32) -> Constant {
    return num
}

o_i64 :: proc(num: i64) -> Constant {
    return num
}

o_f32 :: proc(num: f32) -> Constant {
    return num
}

o_f64 :: proc(num: f64) -> Constant {
    return num
}

o_bool :: proc(value: bool) -> Constant {
    return value
}

Instr :: union {
    InstrAdd,
    InstrSub,
    InstrMul,
    InstrDiv,
    InstrMod,

    InstrNeg,
    InstrNot,

    InstrAnd,
    InstrOr,
    InstrXor,
    InstrShl,
    InstrShr,

    InstrCmpEq,
    InstrCmpNe,
    InstrCmpLt,
    InstrCmpLe,
    InstrCmpGt,
    InstrCmpGe,

    InstrCall,

    InstrPrint,
}

InstrAdd :: struct { dest: Temp, left: Operand, right: Operand }
InstrSub :: struct { dest: Temp, left: Operand, right: Operand }
InstrMul :: struct { dest: Temp, left: Operand, right: Operand }
InstrDiv :: struct { dest: Temp, left: Operand, right: Operand }
InstrMod :: struct { dest: Temp, left, right: Operand }

InstrNeg :: struct { dest: Temp, source: Operand }
InstrNot :: struct { dest: Temp, source: Operand }

InstrAnd :: struct { dest: Temp, left, right: Operand }
InstrOr  :: struct { dest: Temp, left, right: Operand }
InstrXor :: struct { dest: Temp, left, right: Operand }
InstrShl :: struct { dest: Temp, left, right: Operand }
InstrShr :: struct { dest: Temp, left, right: Operand }

InstrCmpEq :: struct { dest: Temp, left: Operand, right: Operand }
InstrCmpNe :: struct { dest: Temp, left: Operand, right: Operand }
InstrCmpLt :: struct { dest: Temp, left: Operand, right: Operand }
InstrCmpLe :: struct { dest: Temp, left: Operand, right: Operand }
InstrCmpGt :: struct { dest: Temp, left: Operand, right: Operand }
InstrCmpGe :: struct { dest: Temp, left: Operand, right: Operand }

InstrCall :: struct { func: string }

InstrPrint :: struct { source: Operand }

TermInstr :: union {
	TermInstrJmp,
	TermInstrRet,
	TermInstrJeq,
}

TermInstrJmp :: struct { dest: string }
TermInstrJeq :: struct { source: Operand, dest_eq: string, dest_ne: string }
TermInstrRet :: struct {  }

i_add :: proc(dest: Temp, left: Operand, right: Operand) -> InstrAdd {
    return { dest = dest, left = left, right = right }
}

i_sub :: proc(dest: Temp, left: Operand, right: Operand) -> InstrSub {
    return { dest = dest, left = left, right = right }
}

i_mul :: proc(dest: Temp, left: Operand, right: Operand) -> InstrMul {
    return { dest = dest, left = left, right = right }
}

i_div :: proc(dest: Temp, left: Operand, right: Operand) -> InstrDiv {
    return { dest = dest, left = left, right = right }
}

i_mod :: proc(dest: Temp, left: Operand, right: Operand) -> InstrMod {
	return { dest = dest, left = left, right = right }
}

i_neg :: proc(dest: Temp, source: Operand) -> InstrNeg {
	return { dest = dest, source = source }
}

i_not :: proc(dest: Temp, source: Operand) -> InstrNot {
	return { dest = dest, source = source }
}

i_and :: proc(dest: Temp, left, right: Operand) -> InstrAnd {
	return { dest = dest, left = left, right = right }
}

i_or :: proc(dest: Temp, left, right: Operand) -> InstrOr  {
	return { dest = dest, left = left, right = right }
}

i_xor :: proc(dest: Temp, left, right: Operand) -> InstrXor {
	return { dest = dest, left = left, right = right }
}

i_shl :: proc(dest: Temp, left, right: Operand) -> InstrShl {
	return { dest = dest, left = left, right = right }
}

i_shr :: proc(dest: Temp, left, right: Operand) -> InstrShr {
	return { dest = dest, left = left, right = right }
}

i_cmp_eq :: proc(dest: Temp, left: Operand, right: Operand) -> InstrCmpEq {
    return { dest = dest, left = left, right = right }
}

i_cmp_ne :: proc(dest: Temp, left: Operand, right: Operand) -> InstrCmpNe {
    return { dest = dest, left = left, right = right }
}

i_cmp_lt :: proc(dest: Temp, left: Operand, right: Operand) -> InstrCmpLt {
    return { dest = dest, left = left, right = right }
}

i_cmp_le :: proc(dest: Temp, left: Operand, right: Operand) -> InstrCmpLe {
    return { dest = dest, left = left, right = right }
}

i_cmp_gt :: proc(dest: Temp, left: Operand, right: Operand) -> InstrCmpGt {
    return { dest = dest, left = left, right = right }
}

i_cmp_ge :: proc(dest: Temp, left: Operand, right: Operand) -> InstrCmpGe {
    return { dest = dest, left = left, right = right }
}

i_call :: proc(func: string) -> InstrCall {
	return { func = func }
}

i_print :: proc(source: Operand) -> InstrPrint {
    return { source = source }
}

ti_jmp :: proc(dest: string) -> TermInstrJmp {
	return { dest = dest }
}

ti_jeq :: proc(source: Operand, dest_eq: string, dest_ne: string) -> TermInstrJeq {
	return { source = source, dest_eq = dest_eq, dest_ne = dest_ne }
}

ti_ret :: proc() -> TermInstrRet {
	return { }
}

Block :: struct {
	instructions: [dynamic]Instr,
	terminator: TermInstr,
}

Func :: struct {
	blocks: map[string]Block,
}

Program :: struct {
	funcs: map[string]Func,
}
