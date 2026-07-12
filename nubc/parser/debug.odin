package parser

import "core:fmt"

dump_program :: proc(program: ^Program) {
    for func in program.funcs {
        dump_func(func)
    }

    fmt.println()
}

dump_func :: proc(func: ^Func) {
    fmt.printf("func %s:\n", func.name)
    dump_stmt(func.body, 1)
}

dump_stmt :: proc(stmt: ^Stmt, indent: int) {
    print_indent(indent)
    switch s in stmt^ {
        case StmtBlock:
            fmt.println("Block:")
            for inner in s.statements {
                dump_stmt(inner, indent + 1)
            }
        case StmtIf:
            fmt.println("If:")
            print_indent(indent + 1)
            fmt.println("condition:")
            dump_expr(s.condition, indent + 2)
            print_indent(indent + 1)
            fmt.println("body:")
            dump_stmt(s.body, indent + 2)
        case StmtFor:
            fmt.println("For:")
            print_indent(indent + 1)
            fmt.println("condition:")
            dump_expr(s.condition, indent + 2)
            print_indent(indent + 1)
            fmt.println("body:")
            dump_stmt(s.body, indent + 2)
        case StmtReturn:
            fmt.println("Return")
        case StmtCall:
            fmt.println("Call")
            print_indent(indent + 1)
            fmt.println("func:")
            dump_expr(s.func, indent + 2)
    }
}

dump_expr :: proc(expr: ^Expr, indent: int) {
    print_indent(indent)
    switch e in expr^ {
        case ExprBoolLit:
            fmt.printf("BoolLit(%v)\n", e.value)
        case ExprNumberLit:
            fmt.printf("NumberLit(%v)\n", e.value)
        case ExprBinaryOp:
            fmt.printf("BinaryOp(%v):\n", e.op)
            dump_expr(e.left, indent + 1)
            dump_expr(e.right, indent + 1)
        case ExprUnaryOp:
            fmt.printf("UnaryOp(%v):\n", e.op)
            dump_expr(e.operand, indent + 1)
        case ExprIdent:
            fmt.printf("Ident(%v):\n", e.name)
    }
}

print_indent :: proc(indent: int) {
    for _ in 0..<indent {
        fmt.print("  ")
    }
}
