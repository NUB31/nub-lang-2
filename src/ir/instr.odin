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
    InstrCopy,

    InstrPrint,
}

InstrAdd :: struct { dest: Temp, left: Temp, right: Temp }
InstrSub :: struct { dest: Temp, left: Temp, right: Temp }
InstrMul :: struct { dest: Temp, left: Temp, right: Temp }
InstrDiv :: struct { dest: Temp, left: Temp, right: Temp }
InstrMod :: struct { dest: Temp, left: Temp, right: Temp }

InstrNeg :: struct { dest: Temp, source: Temp }
InstrNot :: struct { dest: Temp, source: Temp }

InstrAnd :: struct { dest: Temp, left: Temp, right: Temp }
InstrOr  :: struct { dest: Temp, left: Temp, right: Temp }
InstrXor :: struct { dest: Temp, left: Temp, right: Temp }
InstrShl :: struct { dest: Temp, left: Temp, right: Temp }
InstrShr :: struct { dest: Temp, left: Temp, right: Temp }

InstrCmpEq :: struct { dest: Temp, left: Temp, right: Temp }
InstrCmpNe :: struct { dest: Temp, left: Temp, right: Temp }
InstrCmpLt :: struct { dest: Temp, left: Temp, right: Temp }
InstrCmpLe :: struct { dest: Temp, left: Temp, right: Temp }
InstrCmpGt :: struct { dest: Temp, left: Temp, right: Temp }
InstrCmpGe :: struct { dest: Temp, left: Temp, right: Temp }

InstrCall :: struct { func: string }
InstrCopy :: struct { dest: Temp, value: u64 }

InstrPrint :: struct { source: Temp }

TermInstr :: union {
    TermInstrJmp,
    TermInstrRet,
    TermInstrJeq,
}

TermInstrJmp :: struct { dest: BlockIndex }
TermInstrJeq :: struct { source: Temp, dest_eq: BlockIndex, dest_ne: BlockIndex }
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
