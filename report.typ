#import "report-template.typ": report

#show: report.with(
  title: "Pending",
  subject: "Seminar II",
  authors: (
    "Alejandro García - 100451059",
  ),
)

#show link: set text(fill: blue)

#show table: set text(size: 9.5pt)
#set table(
  align: (x, y) => if y == 0 { center } else { left },
  inset: (x: 8pt, y: 4pt),
  stroke: (x, y) => if y <= 1 { (top: 0.5pt) },
)

#outline(title: [ÍNDICE GENERAL], indent: auto) 
#pagebreak()

#outline(title: [ÍNDICE DE FIGURAS], target: figure.where(kind: image)) 
#pagebreak()

#outline(title: [ÍNDICE DE TABLAS], target: figure.where(kind: table)) 
#pagebreak()

// Body: Starts with Arabic 1
#set page(numbering: "1") 
#counter(page).update(1)

= Introducción
Introducción