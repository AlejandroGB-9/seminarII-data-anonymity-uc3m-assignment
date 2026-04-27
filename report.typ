#import "report-template.typ": report

#show: report.with(
  title: "Pending",
  subject: "Seminar II",
  authors: (
    "Alejandro García - 100451059",
  ),
)

#show link: set text(fill: blue)

#set table(
  align: (x, y) => if y == 0 { center } else { left },
  inset: (x: 8pt, y: 4pt),
  stroke: (x, y) => if y <= 1 { (top: 0.5pt) },
)

#outline(title: [Index], indent: auto)

#pagebreak()

= Introduction



