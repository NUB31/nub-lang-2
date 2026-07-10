package ir

Type :: enum {
    U8, U16, U32, U64,
    I8, I16, I32, I64,
    F32, F64,
    Bool,
}

Temp :: struct {
    num: int,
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

TermInstrJmp :: struct { dest: BlockHandle }
TermInstrJeq :: struct { source: Operand, dest_eq: BlockHandle, dest_ne: BlockHandle }
TermInstrRet :: struct {  }

Block :: struct {
    instructions: [dynamic]Instr,
    terminator: TermInstr,
}

Func :: struct {
    blocks: map[BlockHandle]Block,
}

Program :: struct {
    funcs: map[string]Func,
}

const_u8 :: proc(num: u8) -> Constant {
    return num
}

const_u16 :: proc(num: u16) -> Constant {
    return num
}

const_u32 :: proc(num: u32) -> Constant {
    return num
}

const_u64 :: proc(num: u64) -> Constant {
    return num
}

const_i8 :: proc(num: i8) -> Constant {
    return num
}

const_i16 :: proc(num: i16) -> Constant {
    return num
}

const_i32 :: proc(num: i32) -> Constant {
    return num
}

const_i64 :: proc(num: i64) -> Constant {
    return num
}

const_f32 :: proc(num: f32) -> Constant {
    return num
}

const_f64 :: proc(num: f64) -> Constant {
    return num
}

const_bool :: proc(value: bool) -> Constant {
    return value
}
