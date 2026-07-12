package parser

Program :: struct {
    funcs: [dynamic]^Func,
}

Func :: struct {
    name: string,
    body: ^Stmt,
}

Stmt :: union {
    Block,
    If,
    For,
    Call,
    Return,
}

Block :: struct {
    statements: [dynamic]^Stmt
}

If :: struct {
    condition: ^Expr,
    body: ^Stmt,
}

For :: struct {
    condition: ^Expr,
    body: ^Stmt,
}

Call :: struct {
    func: ^Expr,
}

Return :: struct {
}

Expr :: union {
    BoolLit,
    NumberLit,
    BinaryOp,
    UnaryOp,
    Ident,
}

BoolLit :: struct {
    value: bool,
}

NumberLit :: struct {
    value: u64,
}

BinaryOpKind :: enum {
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
}

BinaryOp :: struct {
    left: ^Expr,
    op: BinaryOpKind,
    right: ^Expr,
}

UnaryOpKind :: enum {
    Neg,
    Not,
}

UnaryOp :: struct {
    operand: ^Expr,
    op: UnaryOpKind,
}

Ident :: struct {
    name: string,
}

Type :: enum {
    U8, U16, U32, U64,
    I8, I16, I32, I64,
    F32, F64,
    Bool,
}

make_program :: proc(funcs: [dynamic]^Func) -> ^Program {
    program := new(Program)
    program.funcs = funcs
    return program
}

make_func :: proc(name: string, body: ^Stmt) -> ^Func {
    func := new(Func)
    func.name = name
    func.body = body
    return func
}

make_block :: proc(statements: [dynamic]^Stmt) -> ^Stmt {
    stmt := new(Stmt)
    stmt^ = Block { statements }
    return stmt
}

make_if :: proc(condition: ^Expr, body: ^Stmt) -> ^Stmt {
    stmt := new(Stmt)
    stmt^ = If { condition, body }
    return stmt
}

make_for :: proc(condition: ^Expr, body: ^Stmt) -> ^Stmt {
    stmt := new(Stmt)
    stmt^ = For { condition, body }
    return stmt
}

make_call :: proc(func: ^Expr) -> ^Stmt {
    stmt := new(Stmt)
    stmt^ = Call { func }
    return stmt
}

make_return :: proc() -> ^Stmt {
    stmt := new(Stmt)
    stmt^ = Return {}
    return stmt
}

make_bool_lit :: proc(value: bool) -> ^Expr {
    expr := new(Expr)
    expr^ = BoolLit { value }
    return expr
}

make_number_lit :: proc(value: u64) -> ^Expr {
    expr := new(Expr)
    expr^ = NumberLit { value }
    return expr
}

make_ident :: proc(name: string) -> ^Expr {
    expr := new(Expr)
    expr^ = Ident { name }
    return expr
}

make_binary_op :: proc(left: ^Expr, op: BinaryOpKind, right: ^Expr) -> ^Expr {
    expr := new(Expr)
    expr^ = BinaryOp { left, op, right }
    return expr
}

make_unary_op :: proc(operand: ^Expr, op: UnaryOpKind) -> ^Expr {
    expr := new(Expr)
    expr^ = UnaryOp { operand, op }
    return expr
}
