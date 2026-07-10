package parser

Type :: enum {
    U8, U16, U32, U64,
    I8, I16, I32, I64,
    F32, F64,
    Bool,
}

Expr :: union {
    BoolLit,
    NumberLit,
    BinaryOp,
    UnaryOp,
}

BoolLit :: struct {
    value: bool,
}

NumberLit :: struct {
    value: u64,
}

BinaryOp :: struct {
    left: ^Expr,
    op: enum {
        Add,
        Sub,
        Mul,
        Div,
        Mod,
        And,
        Or,
        Xor,
        Shl,
        Shr,
        CmpEq,
        CmpNe,
        CmpLt,
        CmpLe,
        CmpGt,
        CmpGe,
    },
    right: ^Expr,
}

UnaryOp :: struct {
    operand: ^Expr,
    op: enum {
        Neg,
        Not,
    }
}

Block :: struct {
    statements: [dynamic]Stmt
}

If :: struct {
    condition: ^Expr,
    then: ^Stmt,
}

Print :: struct {
    value: ^Expr,
}

Return :: struct {
}

Stmt :: union {
    Block,
    If,
    Print,
    Return,
}

Func :: struct {
    name: string,
    body: ^Stmt,
}

Program :: struct {
    funcs: [dynamic]Func,
}
