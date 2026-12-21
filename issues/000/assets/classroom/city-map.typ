// Original editorial artwork by Blit. SPDX-License-Identifier: CC-BY-4.0
// Landmarks are shared by the poster, the clickable street plan and the route notes.
#let vector(body,vb,w,alt) = image(bytes(
  "<svg xmlns='http://www.w3.org/2000/svg' viewBox='"+vb+"'>" + body + "</svg>"
),format:"svg",width:w,alt:alt)
#let atlas(half) = {
  let x = if half == 0 {"0"} else {"168"}
  let src = read("city-plan.svg").replace("width=\"336\" height=\"252\" viewBox=\"0 0 336 252\"",
    "width=\"168\" height=\"252\" viewBox=\""+x+" 0 168 252\"")
  image(bytes(src),format:"svg",width:168mm,alt:"A fictional tram route between five neighborhoods")
}
#let shop = "<path fill='#ffd597' d='M14 40V23L76 19L84 28V75L69 83L14 79Z'/>
<path fill='#ec9467' d='M69 34L84 28V75L69 83Z'/>
<path fill='#498989' d='M22 55L40 56V80L22 79ZM45 56L64 57V72L45 71Z'/>
<path d='M25 59H36V69H25Z' fill='#9edac7'/><path d='M54 57V72M74 47L81 43V59L74 63Z' />
<path d='M25 17L76 16L84 25L70 30L14 28Z' fill='#446676'/>
<path d='M9 42L17 28L69 30L84 25L91 39L74 48L9 45Z' fill='#fff7db'/>
<path d='M12 43L18 29L25 29L20 44ZM30 44L33 29L41 30L40 45ZM50 46L49 30L56 30L60 46ZM67 47L64 30L70 30L76 46ZM83 43L77 28L84 26L90 39Z' fill='#e65b33' stroke='none'/>
<path d='M9 44 Q11 56 20 46Q25 56 30 46Q35 57 40 47Q45 57 50 47Q55 59 60 48Q68 58 74 47' fill='#fff3d1'/>
<path d='M42 69h24l-2 7H43Z' fill='#ea754b'/><path d='M46 69q2 -8 7 -2q6 -7 9 2' fill='#7da55f'/>
<path d='M10 81H90'/><path d='M26 25V10H58V26Z' fill='#fce9b6'/><path d='M34 19q4 -10 15 -3l1 4H34Z' fill='#d78243'/>"
#let station = "<path d='M7 78H93M16 73V40H85V73Z' fill='#efb487'/>
<path d='M9 43L24 26H76L92 43Z' fill='#448282'/><path d='M29 75V33L50 12L71 33V75Z' fill='#ffedbf'/>
<path d='M23 36L50 8L77 36L72 40L50 18L28 40Z' fill='#d26539'/>
<circle cx='50' cy='35' r='8' fill='#fffdf1'/><path d='M50 29V35L54 37'/>
<path d='M35 74V61C35 43 65 43 65 61V74Z' fill='#364e54'/>
<path d='M18 52h6v11h-6ZM76 52h6v11h-6Z' fill='#c9eeee'/>
<rect x='39' y='53' width='22' height='24' rx='5' fill='#f4ad34'/>
<path d='M41 57H59V66H41ZM50 57V66' fill='#c8ebde'/><path d='M42 77L31 87M58 77L69 87M40 82H60'/>
<circle cx='50' cy='71' r='2' fill='#fff5ca'/>"
#let atelier = "<path d='M6 80H94M57 53L61 11H72L75 48' fill='#f7a976'/><path d='M58 11H73V17H58Z' fill='#cd653b'/>
<path d='M13 79V46L34 29V46L55 29V46L77 29V79Z' fill='#f5cc95'/>
<path d='M77 29L88 43V79H77Z' fill='#cd795f'/><path d='M9 47L34 26L35 33L13 52ZM30 47L55 26L56 33L34 52ZM51 47L77 26L78 33L55 52Z' fill='#49797b'/>
<path d='M18 56h12v11H18ZM36 56h12v11H36ZM54 56h17v23H54Z' fill='#80bdc4'/>
<path d='M54 63H71M54 69H71M23 57V66M42 57V66'/>
<circle cx='15' cy='75' r='7' fill='#9ec76e'/><circle cx='23' cy='77' r='5' fill='#79ab64'/>
<path d='M82 22V9M76 15H88'/>"
#let tower = "<path d='M10 84H90M32 43L24 84M68 43L76 84M29 58L73 78M71 58L26 78M29 58H71' stroke-width='4'/>
<path d='M25 22V43Q50 59 75 43V22Z' fill='#e49f5c'/><ellipse cx='50' cy='22' rx='25' ry='10' fill='#ffdb97'/>
<path d='M22 23L48 6L78 23Q52 36 22 23Z' fill='#578a94'/>
<path d='M34 30V46M42 32V49M51 32V51M60 31V49M68 30V46M25 34Q50 48 75 34'/>
<path d='M76 29V83M82 30V83M77 36H82M77 43H82M77 50H82M77 57H82M77 64H82M77 71H82M77 78H82'/>
<path d='M16 83V65'/><path d='M14 72C-1 69 13 47 16 47S32 71 17 72Z' fill='#93b967'/>"
#let bridge = "<path d='M4 71Q50 67 96 71L94 79Q50 89 5 79Z' fill='#8accce' stroke='none'/>
<path d='M5 54Q50 23 95 54V71H80Q76 43 50 43Q24 43 20 71H5Z' fill='#ebb788'/>
<path d='M4 50Q50 16 96 50L96 55Q50 24 4 55Z' fill='#fff4d5'/>
<path d='M12 43V23M88 43V23M24 37V27M37 32V22M50 31V21M63 32V22M76 37V27M12 34Q50 9 88 34'/>
<path d='M7 15H17L15 25H9ZM83 15H93L91 25H85Z' fill='#ffc54c'/>
<path d='M6 15L12 9L18 15ZM82 15L88 9L94 15Z' fill='#497779'/>
<path d='M16 52L23 60M34 42L29 36M50 33V42M67 37L63 45M84 51L77 59M9 76H21M28 72H41M46 80H61M52 74H77'/>"
#let landmark(stop,w) = {
  let body = (Market:shop,Station:station,Atelier:atelier,Tower:tower,Bridge:bridge).at(stop.landmark)
  vector("<g stroke='#223d41' stroke-width='2.15' fill='none' stroke-linejoin='round' stroke-linecap='round'>"+body+"</g>","0 0 100 94",w,stop.landmark)
}
#let needle = vector("<circle cx='18' cy='18' r='16.5' stroke='#18413d' stroke-width='.6' fill='#fffbeb'/><path d='M18 2L21 15L31 18L21 21L18 33L15 21L5 18L15 15Z' fill='#164641'/><path d='M18 1L22 19L18 17L14 19Z' fill='#ff6524'/><circle cx='18' cy='18' r='1.5' fill='#fffbeb'/>","0 0 36 36",17mm,"Compass")
