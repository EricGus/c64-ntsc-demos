!macro same .a { !if (.a>>8) != (*>>8) { !error "timing loop crosses a page ",.a } }
!macro w .n { !if .n=0 { } else { !if .n&1 { bit $ea
 !fill (.n-3)/2,$ea } else { !fill .n/2,$ea } } }
!macro waitx .n { !if .n>12 { ldx #(.n-3)/5
.l dex
 bne .l
 +same .l
 +w (.n-1)-5*((.n-3)/5) } else { +w .n } }
