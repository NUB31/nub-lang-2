package ir

Type :: enum {
    U8, U16, U32, U64,
    I8, I16, I32, I64,
    F32, F64,
    Bool,
}

OperandTemp :: struct {
    num: int,
    type: Type,
}

OperandConst :: union {
    u8, u16, u32, u64,
    i8, i16, i32, i64,
    f32, f64,
    bool,
}

OperandFunc :: struct {
    name: string,
}

Operand :: union {
    OperandTemp,
    OperandConst,
    OperandFunc,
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

InstrAdd :: struct { dest: OperandTemp, left: Operand, right: Operand }
InstrSub :: struct { dest: OperandTemp, left: Operand, right: Operand }
InstrMul :: struct { dest: OperandTemp, left: Operand, right: Operand }
InstrDiv :: struct { dest: OperandTemp, left: Operand, right: Operand }
InstrMod :: struct { dest: OperandTemp, left: Operand, right: Operand }

InstrNeg :: struct { dest: OperandTemp, source: Operand }
InstrNot :: struct { dest: OperandTemp, source: Operand }

InstrAnd :: struct { dest: OperandTemp, left: Operand, right: Operand }
InstrOr  :: struct { dest: OperandTemp, left: Operand, right: Operand }
InstrXor :: struct { dest: OperandTemp, left: Operand, right: Operand }
InstrShl :: struct { dest: OperandTemp, left: Operand, right: Operand }
InstrShr :: struct { dest: OperandTemp, left: Operand, right: Operand }

InstrCmpEq :: struct { dest: OperandTemp, left: Operand, right: Operand }
InstrCmpNe :: struct { dest: OperandTemp, left: Operand, right: Operand }
InstrCmpLt :: struct { dest: OperandTemp, left: Operand, right: Operand }
InstrCmpLe :: struct { dest: OperandTemp, left: Operand, right: Operand }
InstrCmpGt :: struct { dest: OperandTemp, left: Operand, right: Operand }
InstrCmpGe :: struct { dest: OperandTemp, left: Operand, right: Operand }

InstrCall :: struct { func: Operand }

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
