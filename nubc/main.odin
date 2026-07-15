package main

import "core:strings"
import "core:os"
import "core:fmt"
import "ir"
import parser "parser2"

VERBOSE := true

main :: proc() {
    if len(os.args) == 1 {
        fmt.eprintln("no input files")
        os.exit(1)
    }

    fmt.set_user_formatters(new(map[typeid]fmt.User_Formatter))

    for arg in os.args[1:] {
        file_content, err := os.read_entire_file(arg, context.allocator)
        if err != nil {
            os.print_error(os.stderr, err, "failed to read file. os error")
            return
        }

        compile_file(arg, transmute(string) file_content)
    }
}

compile_file :: proc(file_name: string, file_content: string) {
    tokens := parser.lex(file_content)

    parse_context := parser.make_parse_context(file_name, tokens)
    program, ok := parser.parse_program(&parse_context)
    for diagnostic in parse_context.diagnostics {
        parser.print_diagnostic(diagnostic, file_content)
    }

    if !ok {
        fmt.eprintln("compiler error: parser failed")
        return
    }

    ir_ctx: ir.Context
    gen_program(&ir_ctx, program)

    sb: strings.Builder
    ir.qbe_emit(&sb, &ir_ctx.program)

    fmt.print(strings.to_string(sb))

    if err := os.make_directory(".build"); err != nil && err != .Exist {
        os.print_error(os.stderr, err, "failed to create build output directory. os error")
        os.exit(1)
    }

    if err := os.write_entire_file(".build/out.ssa", strings.to_string(sb)); err != nil {
        os.print_error(os.stderr, err, "failed to write ssa file to output directory. os error")
        os.exit(1)
    }

    qbe_exit_code, qbe_err := run_command("qbe", ".build/out.ssa", "-o", ".build/out.S")
    if qbe_err != nil {
        os.print_error(os.stderr, qbe_err, "failed to run qbe backend for code generation. os error")
        os.exit(1)
    }

    if qbe_exit_code != 0 {
        fmt.eprintfln("compiler error: qbe exited with exit code %v", qbe_exit_code)
        os.exit(1)
    }

    gcc_exit_code, gcc_err := run_command("gcc", ".build/out.S", "runtime/runtime.a", "-g", "-o", ".build/out")
    if gcc_err != nil {
        os.print_error(os.stderr, gcc_err, "failed to run gcc for linking. os error")
        os.exit(1)
    }

    if gcc_exit_code != 0 {
        fmt.eprintfln("compiler error: gcc exited with exit code %v", gcc_exit_code)
        os.exit(1)
    }
}

run_command :: proc(args: ..string) -> (exit_code: int, err: os.Error) {
    desc := os.Process_Desc { command = args }

    if VERBOSE {
        desc.stderr = os.stderr
    }

    process := os.process_start(desc) or_return
    state := os.process_wait(process) or_return
    return state.exit_code, nil
}
