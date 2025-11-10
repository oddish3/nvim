; extends

((fenced_code_block
    (info_string) @quarto.info
    (code_fence_content) @injection.content)
 (#match? @quarto.info "\\{[^}\n]*\\.?[Rr]\\b")
 (#set! injection.language "r")
 (#set! injection.combined)
 (#set! injection.include-children))

((fenced_code_block
    (info_string) @quarto.info
    (code_fence_content) @injection.content)
 (#match? @quarto.info "\\{[^}\n]*\\.?[Bb]ash\\b")
 (#set! injection.language "bash")
 (#set! injection.combined)
 (#set! injection.include-children))

