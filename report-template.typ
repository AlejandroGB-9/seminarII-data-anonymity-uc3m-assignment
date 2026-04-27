#let report(
  title: "Report Title",
  subtitle: none,
  subject: "Subject Name",
  authors: (),
  group: none,
  university: "Universidad Carlos III de Madrid",
  program: "Master in Cybersecurity",
  logo-path: "images/logo-uc3m.png",
  long-logo-path: "images/logo-uc3m-long.png",
  date: datetime.today(),
  body
) = {
  // Front page
  set page(header: none, numbering: none)
  
  align(center)[
    #v(2cm)
    #image(logo-path, height: 12cm)
    #v(1cm)
    #text(size: 24pt, weight: "bold")[#subject]
    #v(0.5cm)
    #text(size: 18pt)[
      #title
      #if subtitle != none [\ #subtitle]
    ]
    #v(2cm)
    #text(size: 14pt)[
      *Authors:*\
      #for author in authors [
        #author \
      ]
    ]
    #if group != none [
      #v(1cm)
      #text(size: 14pt)[*#group*]
    ]
    #v(1cm)
    #text(size: 12pt)[
      #program
    ]
    #v(1cm)
    #text(size: 12pt)[
      #university\
      #date.display("[month repr:long], [year]")
    ]
  ]
  
  pagebreak()
  
  // Content pages setup
  set page(
    header: grid(
      columns: 2,
      align: (left, right),
      gutter: 1fr,
      pad(left: -0.3cm, image(long-logo-path, height: 0.7cm)),
      align(right + horizon)[
        #if group != none [
          #subject - #group
        ] else [
          #subject
        ]
      ]
    ),
    numbering: "1"
  )

  set par(justify: true)
  set heading(numbering: "1.1")
  
  counter(page).update(1)

  body
}
