package parser

import "core:fmt"

DiagnosticSeverity :: enum {
    Info,
    Warning,
    Error,
}

DiangosticFileInfo :: struct {
    name: string,
    start_index: int,
    end_index: int,
}

Diagnostic :: struct {
    message: string,
    severity: DiagnosticSeverity,
    file_info: Maybe(DiangosticFileInfo)
}

make_diagnostic :: proc(severity: DiagnosticSeverity, message: string, file_info: Maybe(DiangosticFileInfo)) -> Diagnostic {
    return {
        message = message,
        severity = severity,
        file_info = file_info,
    }
}

COLOR_ERROR     :: "\e[0;31m"
COLOR_WARNING   :: "\e[0;33m"
COLOR_INFO      :: "\e[0;34m"
COLOR_WHIE_BOLD :: "\e[1;37m"
COLOR_WHITE_DIM :: "\e[0;37m"
COLOR_RESET     :: "\e[0m"

print_diagnostic :: proc(diagnostic: Diagnostic, source_file: string) {
    if file_info, ok := diagnostic.file_info.(DiangosticFileInfo); ok {
        line, col, line_start_index, line_end_index := get_diagnostic_file_preview_values(source_file, file_info.start_index, file_info.end_index)

        fmt.eprintf("%v%v:%v:%v%v ", COLOR_WHIE_BOLD, file_info.name, line, col, COLOR_RESET)

        print_diagnostic_severity_and_message(diagnostic.severity, diagnostic.message)
        fmt.eprintln()

        fmt.eprintf(" %v%3v %v%v", COLOR_WHITE_DIM, line, "│", COLOR_RESET)
        fmt.eprintf(source_file[line_start_index:line_end_index])
        fmt.eprintln()

        underline_start := file_info.start_index - line_start_index
        underline_len := file_info.end_index - file_info.start_index

        fmt.eprintf("     %v│%v", COLOR_WHITE_DIM, COLOR_RESET)

        for i := 0; i < underline_start; i += 1 {
            fmt.eprintf(" ")
        }

        for i := 0; i < underline_len; i += 1 {
            switch diagnostic.severity {
                case .Info:
                    fmt.eprintf("%v^%v", COLOR_INFO, COLOR_RESET)
                case .Warning:
                    fmt.eprintf("%v^%v", COLOR_WARNING, COLOR_RESET)
                case .Error:
                    fmt.eprintf("%v^%v", COLOR_ERROR, COLOR_RESET)
            }
        }

        fmt.eprintln()
    } else {
        print_diagnostic_severity_and_message(diagnostic.severity, diagnostic.message)
        fmt.eprintln()
    }
}

@(private)
print_diagnostic_severity_and_message :: proc(severity: DiagnosticSeverity, message: string) {
    switch severity {
        case .Info:
            fmt.eprintf("%vinfo:%v %v", COLOR_INFO, COLOR_RESET, message)
        case .Warning:
            fmt.eprintf("%vwarning:%v %v", COLOR_WARNING, COLOR_RESET, message)
        case .Error:
            fmt.eprintf("%verror:%v %v", COLOR_ERROR, COLOR_RESET, message)
    }
}

@(private)
get_diagnostic_file_preview_values :: proc(file_content: string, token_start_index: int, token_end_index: int) -> (line := 1, col := 0, line_start_index: int, line_end_index: int) {
    for i := token_start_index; i >= 0; i -= 1 {
        if file_content[i] == '\n' {
            line_start_index = i + 1
            break
        }
    }

    for i := token_end_index; i < len(file_content); i += 1 {
        if file_content[i] == '\n' {
            line_end_index = i
            break
        }
    }

    found_col := false

    for i := token_start_index; i >= 0; i -= 1 {
        if file_content[i] == '\n' {
            line += 1
            found_col = true
        }

        if !found_col {
            col += 1
        }
    }

    return
}
