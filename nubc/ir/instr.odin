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

Const :: union {
    u8, u16, u32, u64,
    i8, i16, i32, i64,
    f32, f64,
    bool,
}

Operand :: union {
    Temp,
    Const,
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
}

InstrAdd :: struct { dest: Temp, left: Operand, right: Operand }
InstrSub :: struct { dest: Temp, left: Operand, right: Operand }
InstrMul :: struct { dest: Temp, left: Operand, right: Operand }
InstrDiv :: struct { dest: Temp, left: Operand, right: Operand }
InstrMod :: struct { dest: Temp, left: Operand, right: Operand }

InstrNeg :: struct { dest: Temp, source: Operand }
InstrNot :: struct { dest: Temp, source: Operand }

InstrAnd :: struct { dest: Temp, left: Operand, right: Operand }
InstrOr  :: struct { dest: Temp, left: Operand, right: Operand }
InstrXor :: struct { dest: Temp, left: Operand, right: Operand }
InstrShl :: struct { dest: Temp, left: Operand, right: Operand }
InstrShr :: struct { dest: Temp, left: Operand, right: Operand }

InstrCmpEq :: struct { dest: Temp, left: Operand, right: Operand }
InstrCmpNe :: struct { dest: Temp, left: Operand, right: Operand }
InstrCmpLt :: struct { dest: Temp, left: Operand, right: Operand }
InstrCmpLe :: struct { dest: Temp, left: Operand, right: Operand }
InstrCmpGt :: struct { dest: Temp, left: Operand, right: Operand }
InstrCmpGe :: struct { dest: Temp, left: Operand, right: Operand }

InstrCall :: struct { func: string }

TermInstr :: union {
    TermInstrJmp,
    TermInstrRet,
    TermInstrJeq,
}

TermInstrJmp :: struct { dest: BlockIndex }
TermInstrJeq :: struct { source: Operand, dest_eq: BlockIndex, dest_ne: BlockIndex }
TermInstrRet :: struct {  }

Block :: struct {
    instructions: [dynamic]Instr,
    terminator: TermInstr,
}

Func :: struct {
    blocks: [dynamic]Block,
}

Program :: struct {
    funcs: map[string]Func,
}
