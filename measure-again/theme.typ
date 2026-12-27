// Physics notes. Chinese and English editions share all equations.
#let zh = sys.inputs.at("lang",default:"zh") == "zh"
#let bi(c,e) = if zh {c} else {e}
#let ink = rgb("112f43")
#let blue = rgb("155f91")
#let rust = rgb("a43d1b")
#let muted = rgb("445e72")
#let teal = rgb("006e66")
#let rule = rgb("c9dadf")
#let head = (sys.inputs.at("sans", default:"Arial"), sys.inputs.at("cjk", default:"Hiragino Sans GB"))
#let face = ("Libertinus Serif", sys.inputs.at("serif",default:"Songti SC"))
#let repo = "https://github.com/ik-ki-11/physics-notes"
#let home = repo+"/tree/main/measure-again"
#let files = repo+"/blob/main/measure-again/"
#let txt(body,sz:9.1pt,c:muted,b:false) = text(font:head,size:sz,fill:c,weight:if b {"bold"} else {"regular"},body)
#let num(n) = if n < 10 {"0"+str(n)} else {str(n)}
#let divider() = line(length:100%,stroke:.5pt+rule)
#let layout(name,short,description,body)={
set document(title:name, author:"OpenAI Codex",date:none,
  description:description)
set page(width:182mm,height:224mm,margin:(x:16.4mm,top:18.2mm,bottom:17.8mm),
  header:context {
    if counter(page).get().first()>1 {
      set par(leading:0pt,spacing:0pt)
      txt(short,sz:8.6pt,c:ink,b:true)
      h(1fr)
      txt(bi("物理随笔      ·      未经同行评议","PHYSICS NOTES      ·      NOT PEER REVIEWED"),sz:8.1pt)
      v(5pt)
      divider()
    }
  },
  footer:context {
    set par(leading:0pt,spacing:0pt)
    divider()
    v(6pt)
    txt(link(home)[OpenAI Codex　·　#bi("代码与复算","Code and data")],sz:8.3pt)
    h(1fr)
    txt(num(counter(page).get().first())+"   /   "+str(counter(page).final().first()),c:blue,sz:8.7pt,b:true)
  })
set text(font:face,fill:ink,lang:bi("zh","en"),region:bi("CN","GB"),size:bi(16.28pt,15.56pt))
set par(justify:true,leading:bi(.88em,.76em),spacing:bi(1.21em,1.17em))
show strong: it=>text(font:head,weight:"bold",fill:ink,size:.93em,it.body)
show raw: set text(font:sys.inputs.at("mono",default:"Menlo"),size:.82em,fill:blue)
show math.equation: set text(font:"New Computer Modern Math",size:.994em)
show math.equation.where(block:true): set block(above:16pt,below:16pt)
show heading.where(level:1): it=>block(above:0pt,below:20pt,width:100%)[
  #set par(leading:.56em,justify:false)
  #txt(it.body,sz:bi(18.4pt,17.0pt),b:true,c:ink)]
body
}
#let sec(n,g,c,e) = {
  pagebreak()
  block(below:7pt)[#txt(num(n)+"     /     "+g,sz:9.3pt,c:blue,b:true)]
  [#heading(level:1,bi(c,e))#label("s"+str(n))]
}
#let to(n) = link(label("s"+str(n)),text(fill:blue,bi("第 "+str(n)+" 节","§"+str(n))))
#let way(n,c,e) = link(label("s"+str(n)),txt(bi(c,e),sz:10.3pt,b:true,c:blue))
#let url(site,c,e) = link(site,text(fill:blue,bi(c,e)))
#let eight = url(repo+"/tree/main/hidden-worlds","《漏看一拍》","Hidden Worlds")
#let nine = url(repo+"/tree/main/quiet-sky","《宇宙只演一次》","Quiet Sky")
#let src(n) = link(files+n+".py",raw(n+".py"))
#let data(n) = link(files+"tables/"+n+".csv",raw(n+".csv"))
#let readme = url(files+"DATA.md","复算说明","reproduction guide")
#let lab = url(repo+"/raw/main/measure-again/experiment.zip","下载离线实验","download the lab")
#let cited(n) = box[#link(label("r"+str(n)))[#text(baseline:-3pt)[#txt("["+str(n)+"]",sz:8pt,c:blue)]]]
#let sub(c,e) = block(above:16pt,below:9pt)[#set par(leading:.6em,justify:false)
  #txt(bi(c,e),sz:bi(12.6pt,12.1pt),b:true,c:blue)]
#let result(it) = block(width:100%,above:17pt,below:15pt,inset:(left:11pt,y:3.5pt),
   stroke:(left:2pt+rust))[
   #set text(size:.965em)
   #set par(leading:.8em,spacing:.91em)
   #it]
#let fine(it) = block(width:100%,above:15pt,below:6pt)[#set text(size:.87em,fill:muted)
  #set par(leading:bi(.8em,.7em),spacing:.7em,justify:false)
  #it]
#let compact(it) = block(width:100%)[
  #set text(size:.978em)
  #set par(leading:bi(.955em,.895em),spacing:1.32em)
  #show math.equation.where(block:true): set block(above:15.5pt,below:15.5pt)
  #it]
#let pic(code,caption,width:100%) = block(width:100%,above:12pt,below:12pt)[
  #align(center)[#image("figures/"+code+bi("-zh.svg","-en.svg"),width:width,alt:caption)]
  #block(above:8pt)[#set par(leading:.48em,justify:false)
    #txt(caption,sz:10pt)]]
#let tab(cols,..cells) = block(width:100%,above:14pt,below:16pt)[
  #set text(size:12.5pt)
  #set par(leading:.48em,justify:false)
  #table(columns:cols,align:(x,y)=>if x==0 {left+horizon}else{center+horizon},
  fill:(x,y)=>if y==0 {rgb("e1eff6")}else if calc.even(y){rgb("f2f6f7")}else{none},
  stroke:none,inset:(x:5pt,y:6.4pt),..cells)]
#let title(c,e) = block(width:100%,below:8pt)[#set par(leading:.5em,justify:false)
    #txt(bi(c,e),sz:bi(27.6pt,26.3pt),b:true,c:ink)]
#let refs=bi("阅读与复算","READING AND REPRODUCTION")
#let ref(i,who,t,url,note)=block(width:100%,above:12pt,below:13pt)[
  #grid(columns:(24pt,1fr),column-gutter:3pt,
    [#txt("["+str(i)+"]",c:blue,b:true,sz:9.8pt)#label("r"+str(i))],
    [#set text(size:14.42pt)
     #set par(leading:.61em,spacing:.57em,justify:false)
     #strong(who) #link(url,text(fill:blue,t)) #linebreak() #text(fill:muted,note)])]
