#let data = json("resume-combined.json")

#set page(
  paper: "a4",
  margin: (x: 1.4cm, y: 1.2cm),
)

#set text(
  font: ("Helvetica Neue", "Helvetica", "Arial"),
  size: 10.5pt,
  lang: "en",
)

#let accent = rgb("#1a3c7a")

#show heading.where(level: 1): it => [
  #set text(size: 13pt, weight: "bold", fill: rgb("#2b2b2b"))
  #it.body
  #v(-0.4em)
  #line(length: 100%, stroke: 0.8pt + rgb("#2b2b2b"))
]

#show heading.where(level: 2): it => [
  #set text(size: 11.5pt, weight: "bold", fill: accent)
  #it.body
  #v(-0.3em)
]

// Date formatting utility
#let months = ("Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec")

#let fmt-date(d) = {
  if d == none or d == "" {
    return "Present"
  }
  let parts = d.split("-")
  let year = parts.at(0)
  if parts.len() >= 2 {
    let m = int(parts.at(1))
    if m >= 1 and m <= 12 {
      months.at(m - 1) + " " + year
    } else {
      year
    }
  } else {
    year
  }
}

// Reusable entry for work/projects/education-like items
#let entry(title: "", org: none, start: "", end: none, details: (), url: none) = block(above: 11pt, below: 10pt)[
  #let s = fmt-date(start)
  #let e = fmt-date(end)
  #let period = s + " – " + e
  
  #grid(
    columns: (1fr, auto),
    gutter: 8pt,
    align(left, {
      if org != none {
        strong(title) + [ at ] + text(fill: accent, strong(org))
      } else {
        strong(title)
      }
    }),
    align(right, text(size: 9.8pt, weight: "medium", period))
  )
  
  #if details.len() > 0 {
    list(..details, tight: true, indent: 0.8em, body-indent: 0.5em)
  }
  #if url != none and url != "" {
    v(3pt)
    link(url)[#text(fill: accent, size: 9.5pt)[↗ #url]]
  }
]

// Section helper
#let section(title, body) = {
  heading(level: 1, title)
  body
  v(12pt)
}

// Header
#align(center)[
  #text(size: 26pt, weight: "bold", fill: accent)[#data.basics.name]
  #v(5pt)
  #text(size: 10.5pt)[
    #link("mailto:" + data.basics.email)[#data.basics.email] 
    • #data.basics.phone 
    • #link(data.basics.website)[LinkedIn]
  ]
]

#v(8pt)
#align(center, text(size: 9.8pt, style: "italic", data.basics.summary))
#v(18pt)

// Main content
#section("Professional Experience")[
  #for job in data.work {
    let highlights = if "highlights" in job and job.highlights != none {
      job.highlights
    } else { () }
    entry(
      title: job.position,
      org: job.company,
      start: job.startDate,
      end: if "endDate" in job { job.endDate } else { none },
      details: highlights
    )
  }
]

#section("Key Projects")[
  #for p in data.projects {
    let details = if "summary" in p and p.summary != none and p.summary != "" {
      (p.summary,)
    } else { () }
    let project-url = if "url" in p and p.url != none and p.url != "" {
      p.url
    } else { none }
    entry(
      title: p.name,
      start: p.startDate,
      end: if "endDate" in p { p.endDate } else { none },
      details: details,
      url: project-url
    )
  }
]

#section("Technical Skills")[
  #for skill in data.skills {
    if "keywords" in skill and skill.keywords != none and skill.keywords.len() > 0 {
      [*#skill.name*: #skill.keywords.join(", ")]
      v(6pt)
    }
  }
]

#section("Education")[
  #for edu in data.education {
    let deg = if "area" in edu and edu.area != "" {
      edu.area
    } else if "studyType" in edu and edu.studyType != "" {
      edu.studyType
    } else { "" }
    let start-d = edu.at("startDate", default: none)
    let end-d = edu.at("endDate", default: none)
    
    grid(
      columns: (1fr, auto),
      gutter: 12pt,
      align(left)[#strong(edu.institution)#if deg != "" [ \ #deg]],
      align(right)[#fmt-date(start-d) – #fmt-date(end-d)]
    )
    if "gpa" in edu and edu.gpa != "" and edu.gpa != none {
      text(size: 9.5pt, fill: rgb("#555"))[GPA: #edu.gpa]
    }
    v(10pt)
  }
]
#v(15pt)
#align(center, text(
  size: 8.5pt, 
  fill: rgb("#666")
)[Generated with Typst from JSON Resume (resume-combined.json) • resume.typ])
