package parser2

Program :: struct {
    funcs: [dynamic]^Func,
}

Func :: struct {
    name: string,
    return_type: ^Type,
    body: ^Stmt,
}

Stmt :: union {
    StmtBlock,
    StmtVarDecl,
    StmtIf,
    StmtFor,
    StmtCall,
    StmtReturn,
    StmtPrint,
}

StmtBlock :: struct {
    statements: [dynamic]^Stmt
}

StmtVarDecl :: struct {
    name: string,
    type: ^Type,
    value: ^Expr,
}

StmtIf :: struct {
    condition: ^Expr,
    body: ^Stmt,
}

StmtFor :: struct {
    condition: ^Expr,
    body: ^Stmt,
}

StmtCall :: struct {
    func: ^Expr,
    parameters: [dynamic]^Expr,
}

StmtReturn :: struct {
}

StmtPrint :: struct {
    value: ^Expr
}

Expr :: union {
    ExprBoolLit,
    ExprNumberLit,
    ExprBinaryOp,
    ExprUnaryOp,
    ExprIdent,
}

ExprBoolLit :: struct {
    value: bool,
}

ExprNumberLit :: struct {
    value: u64,
}

ExprBinaryOpKind :: enum {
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

ExprBinaryOp :: struct {
    left: ^Expr,
    op: ExprBinaryOpKind,
    right: ^Expr,
}

ExprUnaryOpKind :: enum {
    Neg,
    Not,
}

ExprUnaryOp :: struct {
    operand: ^Expr,
    op: ExprUnaryOpKind,
}

ExprIdent :: struct {
    name: string,
}

TypePrimitive :: enum {
    U8, U16, U32, U64,
    I8, I16, I32, I64,
    F32, F64,
    Bool,
    String,
    Void,
}

TypeNamed :: distinct string

TypePointer :: struct {
    base: ^Type,
}

Type :: union {
    TypePrimitive,
    TypeNamed,
    TypePointer,
}

make_program :: proc(funcs: [dynamic]^Func) -> ^Program {
    program := new(Program)
    program.funcs = funcs
    return program
}

make_func :: proc(name: string, return_type: ^Type, body: ^Stmt) -> ^Func {
    func := new(Func)
    func.name = name
    func.return_type = return_type
    func.body = body
    return func
}

make_stmt_block :: proc(statements: [dynamic]^Stmt) -> ^Stmt {
    stmt := new(Stmt)
    stmt^ = StmtBlock { statements }
    return stmt
}

make_stmt_var_decl :: proc(name: string, type: ^Type, value: ^Expr) -> ^Stmt {
    stmt := new(Stmt)
    stmt^ = StmtVarDecl { name, type, value }
    return stmt
}

make_stmt_if :: proc(condition: ^Expr, body: ^Stmt) -> ^Stmt {
    stmt := new(Stmt)
    stmt^ = StmtIf { condition, body }
    return stmt
}

make_stmt_for :: proc(condition: ^Expr, body: ^Stmt) -> ^Stmt {
    stmt := new(Stmt)
    stmt^ = StmtFor { condition, body }
    return stmt
}

make_stmt_call :: proc(func: ^Expr, parameters: [dynamic]^Expr) -> ^Stmt {
    stmt := new(Stmt)
    stmt^ = StmtCall { func, parameters }
    return stmt
}

make_stmt_return :: proc() -> ^Stmt {
    stmt := new(Stmt)
    stmt^ = StmtReturn {}
    return stmt
}

make_stmt_print :: proc(value: ^Expr) -> ^Stmt {
    stmt := new(Stmt)
    stmt^ = StmtPrint { value }
    return stmt
}

make_expr_bool_lit :: proc(value: bool) -> ^Expr {
    expr := new(Expr)
    expr^ = ExprBoolLit { value }
    return expr
}

make_expr_number_lit :: proc(value: u64) -> ^Expr {
    expr := new(Expr)
    expr^ = ExprNumberLit { value }
    return expr
}

make_expr_ident :: proc(name: string) -> ^Expr {
    expr := new(Expr)
    expr^ = ExprIdent { name }
    return expr
}

make_expr_binary_op :: proc(left: ^Expr, op: ExprBinaryOpKind, right: ^Expr) -> ^Expr {
    expr := new(Expr)
    expr^ = ExprBinaryOp { left, op, right }
    return expr
}

make_expr_unary_op :: proc(operand: ^Expr, op: ExprUnaryOpKind) -> ^Expr {
    expr := new(Expr)
    expr^ = ExprUnaryOp { operand, op }
    return expr
}

make_type_primitive :: proc(kind: TypePrimitive) -> ^Type {
    expr := new(Type)
    expr^ = kind
    return expr
}

make_type_named :: proc(name: TypeNamed) -> ^Type {
    expr := new(Type)
    expr^ = name
    return expr
}

make_type_pointer :: proc(to: ^Type) -> ^Type {
    expr := new(Type)
    expr^ = TypePointer { to }
    return expr
}
