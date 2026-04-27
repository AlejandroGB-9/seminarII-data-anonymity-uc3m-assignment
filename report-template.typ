#let report(
  body, 
  title: "Report Title",
  subject: "Subject Name",
  authors: (),
  university: "Universidad Carlos III de Madrid",
  program: "Master in Cybersecurity",
  logo-path: "images/logo-uc3m.png",
  date: datetime.today(),
) = {
  // --- Global Document Settings ---
  set document(title: title, author: authors)
  set text(font: "New Computer Modern", size: 10pt)
  
  set page(
    paper: "a4",
    margin: (top: 2.5cm, bottom: 2.5cm, left: 3cm, right: 3cm),
    footer: context [
      #set text(size: 9.5pt)
      #align(right, counter(page).display())
    ]
  )

  // Spacing: 1.15 line spacing and 6pt between paragraphs
  set par(leading: 0.55em, spacing: 15pt, justify: true) 

  // --- Header Numbering & Spacing ---
  set heading(numbering: "1.1.") 
  show heading: it => {
    v(1.2em, weak: true) // Space before header 
    it
    v(0.8em, weak: true) // Space after header 
  }

  show heading.where(level: 1): it => {
    set align(center)
    set text(size: 12pt, weight: "bold") 
    v(1.2em, weak: true)
    upper(it)
    v(1em, weak: true)
  }

  // --- Figure and Table Spacing/Numbering ---
  set figure(gap: 12pt) 
  set figure(numbering: "1.1") 

  show figure.where(kind: table): set figure.caption(position: top) 
  show figure.where(kind: table): set figure(supplement: [TABLE]) 
  show figure.where(kind: image): set figure(supplement: [Fig.]) 
  
  show figure.caption: it => {
    set text(size: 9.5pt) 
    if it.kind == table {
      set align(center)
      upper(it) 
    } else {
      it 
    }
  }

  // --- Front Page ---
  set page(footer: none, header: none, numbering: none)
  align(center)[
    #v(1cm)
    #image(logo-path, width: 70%)
    #v(1.5cm)
    #text(size: 18pt, weight: "bold", fill: rgb(0, 0, 102))[#subject] 
    #v(0.8cm)
    #text(size: 24pt, weight: "bold")[#title]
    #v(1.5cm)
    #text(size: 16pt)[#university]
    #v(0.4cm)
    #text(size: 14pt)[#program]
    #v(1fr) 
    #text(size: 14pt)[
      *Author(s):*\
      #for author in authors [
        #author \
      ]
    ]
    #v(1fr)
    #text(size: 12pt)[#date.display("[month repr:long], [year]")] 
    #v(1cm)
  ]
  
  pagebreak()
  
  // --- Front Matter (Indices) ---
  set page(numbering: "i")
  counter(page).update(1)

  body
}