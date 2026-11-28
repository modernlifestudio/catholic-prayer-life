# 1.2.0 Prepare / Family / Remember pages (Tom 13:46 and 13:50, 25 Nov 2026).
# Written in our own words from the Catechism (paragraph numbers), Vatican documents and
# bishops' conference material, with short attributed quotes (checked automatically against
# the vatican.va Catechism text by learn_pages.py) and a link to every source.
HUB={'examination':'prepare','learn-holy-days':'pray','learn-rosary':'pray','learn-candles':'pray'}
VAT_EG='https://www.vatican.va/content/francesco/en/apost_exhortations/documents/papa-francesco_esortazione-ap_20131124_evangelii-gaudium.html'
VAT_ARC='https://www.vatican.va/roman_curia/congregations/cfaith/documents/rc_con_cfaith_doc_20160815_ad-resurgendum-cum-christo_en.html'
CIC_919='https://www.vatican.va/archive/cod-iuris-canonici/eng/documents/cic_lib4-cann879-958_en.html'
USCCB_PEN='https://www.usccb.org/prayer-and-worship/sacraments-and-sacramentals/penance'
USCCB_MASS='https://www.usccb.org/prayer-and-worship/the-mass'
MORE=[
{'id':'prepare-confession','hub':'prepare','kind':'teaching','title':'How to go to Confession',
 'intro':["Confession (the sacrament of Penance, or Reconciliation) is where Christ forgives our sins through the priest. The Catechism says its whole power lies in “restoring us to God's grace and joining us with him in an intimate friendship” (CCC 1468)."],
 'sections':[
  ('Before you go','CCC 1454, 1451–1453',["Spend a few quiet minutes with the examination of conscience in this app. Ask the Holy Spirit for light.","Be sorry for your sins. Sorrow that comes from love of God is best, but sorrow out of fear of losing heaven is a real beginning too (CCC 1451–1453)."]),
  ('In the confessional','CCC 1480, 1456',["The priest greets you; you make the Sign of the Cross. You can say how long it has been since your last confession.","Tell him your sins simply. Grave sins should be named, with roughly how often, as far as you can remember (CCC 1456). Lesser sins may be confessed too, and the Church strongly recommends it (CCC 1458).","Listen to his advice and accept the penance he gives you: usually a prayer or a good deed (CCC 1460).","Say an act of contrition. The traditional Act of Contrition is in the Essential prayers; any words of sincere sorrow will do.","The priest gives absolution. Answer “Amen.”"]),
  ('Afterwards','CCC 1459, 1467',["Do your penance soon, and repair any harm you have done where you can (CCC 1459). Thank God; the book's prayers after Confession are in Prepare.","Everything you confess is under the seal: the priest may never reveal it, under very severe penalties (CCC 1467)."]),
 ],
 'closing':["Confession times are usually on your parish website or newsletter. If you are nervous, tell the priest; he is there to help (CCC 1465)."],
 'links':[('USCCB: The Sacrament of Penance',USCCB_PEN)]},
{'id':'prepare-return','hub':'prepare','kind':'teaching','title':'Coming back',
 'intro':["Whether it has been a few months or many years since your last confession or your last Mass, you are welcome. The Church describes conversion through Jesus' parable of the prodigal son, “the center of which is the merciful father” (CCC 1439).","Pope Francis wrote: “whenever we take a step towards Jesus, we come to realize that he is already there, waiting for us with open arms” (Evangelii Gaudium 3)."],
 'sections':[
  ('A first step','CCC 1847, 1465',["God takes the first step, but he waits for ours. The Catechism quotes St Augustine: “God created us without us: but he did not will to save us without us” (CCC 1847).","The priest in Confession acts as the father “who awaits the prodigal son and welcomes him on his return” (CCC 1465)."]),
  ('Going to Confession after a long time','CCC 1456, 1484',["You don't need to remember everything. Tell the priest it has been a long time and that you would like his help. He will guide you through it.","Name the serious sins you remember, as well as you can (CCC 1456). Sins you have honestly forgotten are forgiven with the rest.","If you prefer, ask your parish for an appointment rather than queueing at the usual time."]),
  ('Back to Mass','CCC 2181, 1415',["Come to Mass even before you have been to Confession; you are welcome. If you are aware of grave sin, wait to receive Holy Communion until you have been to Confession (CCC 1415), and you can make a spiritual communion instead (the prayer is in Essential prayers).","If your situation is complicated (for example marriage outside the Church), speak to a priest. There is usually a way forward."]),
 ],
 'closing':[],
 'links':[('Pope Francis, Evangelii Gaudium (2013), 3',VAT_EG),('USCCB: The Sacrament of Penance',USCCB_PEN)]},
{'id':'prepare-mass','hub':'prepare','kind':'teaching','title':'Before Mass',
 'intro':["The Eucharist is “the source and summit of the Christian life” (CCC 1324). A little preparation helps us take part with heart and mind."],
 'sections':[
  ('The day before or on the way','CCC 1385, 1415',["Read the day's readings if you can (Today has a link). Bring an intention to offer at Mass.","Look at your conscience. Anyone aware of having sinned gravely should go to Confession before receiving Holy Communion (CCC 1385, 1415)."]),
  ('The Eucharistic fast','Code of Canon Law, can. 919; CCC 1387',["Do not eat or drink for at least one hour before Holy Communion; water and medicine are allowed (can. 919 §1). The elderly, the sick and those caring for them are excused (can. 919 §3).","Dress and behave in a way that shows “the respect, solemnity, and joy of this moment when Christ becomes our guest” (CCC 1387)."]),
  ('Just before','CCC 1386',["Arrive a few minutes early and kneel or sit quietly. The book's prayers before Mass are in Prepare.","Before Communion we say with the centurion: “Lord, I am not worthy” (CCC 1386)."]),
 ],
 'closing':[],
 'links':[('Code of Canon Law, can. 919',CIC_919),('USCCB: The Mass',USCCB_MASS)]},
{'id':'after-mass','hub':'prepare','kind':'teaching','title':'After Mass',
 'intro':["The Mass ends by sending us out: the very word Mass comes from the sending forth of the faithful, “so that they may fulfill God's will in their daily lives” (CCC 1332)."],
 'sections':[
  ('A few minutes of thanks','CCC 1391, 1394',["If you can, stay for a moment after Communion or after Mass. The principal fruit of Communion is “an intimate union with Christ Jesus” (CCC 1391).","Thank him simply, in your own words, or use one of the book's prayers after Mass and Communion in Prepare."]),
  ('Taking it into the week','CCC 1394, 1396',["Communion strengthens charity, which daily life tends to wear down (CCC 1394). Think of one person you can serve this week.","The Eucharist makes us one Body with all who receive it (CCC 1396): remember the people you prayed with."]),
 ],
 'closing':[],
 'links':[('USCCB: The Mass',USCCB_MASS)]},
{'id':'family-prayer','hub':'family','kind':'teaching','title':'Praying as a family',
 'intro':["The Catechism calls the family “the first place of education in prayer” (CCC 2685): the domestic church, where children learn to pray by praying with their parents."],
 'sections':[
  ('Keep it short and regular','CCC 2685, 2205',["A grace before meals and a few minutes at bedtime are enough to begin. “Daily prayer and the reading of the Word of God strengthen it in charity” (CCC 2205).","Let everyone take a turn to lead; the wheel in Family can choose who leads tonight."]),
  ('Parents first','CCC 2223, 2226',["Parents are the first educators of their children (CCC 2223), and education in faith begins in the earliest years (CCC 2226). Children learn most from seeing their parents pray."]),
 ],
 'closing':[],'links':[]},
{'id':'remember-teaching','hub':'remember','kind':'teaching','title':'Praying for those who have died',
 'intro':["“From the beginning the Church has honored the memory of the dead and offered prayers in suffrage for them” (CCC 1032). Our love and our prayer can still help them."],
 'sections':[
  ('Why we pray for the dead','CCC 958, 1030–1032',["Those who die in God's friendship but are not yet fully purified are assured of heaven; the Church calls this final purification Purgatory (CCC 1030–1031). Our prayers, good works and above all the Mass help them (CCC 1032).","We remain one family in Christ with those who have died (CCC 958)."]),
  ('Practical things you can do','CCC 1371, 1689',["Ask your parish to offer a Mass for the person: the Eucharistic sacrifice is offered for the faithful departed (CCC 1371, 1689).","Pray for them on their anniversary, their birthday, on All Souls' Day (2 November) and through November. Visit the grave if you can.","Save them in “Grief Guidance” so the app can remind you."]),
  ('Funerals, burial and ashes','CCC 2300–2301; Ad resurgendum cum Christo (2016)',["“The bodies of the dead must be treated with respect and charity, in faith and hope of the Resurrection” (CCC 2300).","The Church permits cremation, provided it does not express a denial of faith in the resurrection (CCC 2301). Ashes are to be kept in a sacred place such as a cemetery; they are not to be scattered, divided or kept at home (Ad resurgendum cum Christo, 5–7). Your parish will help with the funeral."]),
 ],
 'closing':[],
 'links':[('Congregation for the Doctrine of the Faith, Ad resurgendum cum Christo (2016)',VAT_ARC)]},
{'id':'remember-what-to-say','hub':'remember','kind':'teaching','title':'What to say to someone grieving',
 'intro':["Comforting the sorrowful and praying for the living and the dead are works of mercy (CCC 2447). You don't need perfect words; being there matters most."],
 'sections':[
  ('Things that help','CCC 2447, 1687',["Say the person's name, and share a memory if you have one.","“I am so sorry. I am praying for you and for N.” Then keep the promise: add them to your intentions.","Offer something specific: a meal, a lift, help with the children, a call next week.","At a funeral the Church welcomes mourners with a word of consolation in the hope of the Resurrection (CCC 1687). A simple “May he rest in peace” or the Eternal Rest prayer says this well."]),
  ('Things to avoid','',["Avoid explaining their loss or hurrying their grief. Listen more than you speak.","Remember them later: anniversaries and the first Christmas are often the hardest."]),
 ],
 'closing':[],'links':[]},
]
