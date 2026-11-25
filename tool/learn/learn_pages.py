"""Single source for the 1.2.0 examination of conscience and teaching pages.
Generates assets/data/learn_pages.json (hidden behind FeatureFlags, OFF) and
/workspace/aso/priest-review-1.2.0.md for a priest to review. Original text written
for Prayer Life; not from the book. English only until reviewed."""
import json,os
PAGES=[
{'id':'examination','title':'Examination of conscience','kind':'examination',
 'intro':[
  "An examination of conscience is a quiet look back at your life in the light of God's word, usually before Confession. The Church asks us to prepare for the sacrament this way (CCC 1454).",
  "Begin by asking the Holy Spirit for light. Go slowly; you don't have to answer every question. Then make an act of contrition and, if you can, go to Confession.",
  "Grave (mortal) sin needs three things together: grave matter, full knowledge and deliberate consent (CCC 1857–1859). If you are unsure about something, ask a priest. Catholics are to confess grave sins at least once a year (CCC 1457, 2042).",
  "This guide is written for Prayer Life, following the Ten Commandments as the Catechism of the Catholic Church sets them out. It is not from the book the app is built on."],
 'sections':[
  ('I am the Lord your God: you shall not have strange gods before me','CCC 2084–2141',[
    "Have I made time for God in prayer, or have I let days go by without turning to him?",
    "Have I doubted or denied my faith deliberately, or put myself in the way of losing it?",
    "Have I trusted in horoscopes, fortune-telling, charms or the occult?",
    "Have I let money, success, pleasure or another person take God's place in my life?",
    "Have I received Holy Communion while aware of unconfessed grave sin (CCC 1385)?",
    "Have I been ashamed to be known as a Christian?"]),
  ('You shall not take the name of the Lord your God in vain','CCC 2142–2167',[
    "Have I used the name of God, Jesus, Mary or the saints carelessly or in anger?",
    "Have I sworn an oath falsely or broken a promise made to God?",
    "Have I mocked holy things or people consecrated to God?"]),
  ('Remember to keep holy the Lord\u2019s Day','CCC 2168–2195',[
    "Have I missed Mass on a Sunday or holy day of obligation without a serious reason (CCC 2180–2181)?",
    "At Mass, have I let myself be distracted on purpose, or arrived late or left early without reason?",
    "Have I kept Sunday as a day of rest, family and worship, as far as I can?",
    "Have I made others work unnecessarily on Sunday?"]),
  ('Honour your father and your mother','CCC 2197–2257',[
    "Have I shown respect, gratitude and care to my parents, especially in their old age or illness?",
    "As a parent, have I cared for my children's bodies and souls, taught them the faith and given them a good example?",
    "Have I been unjust or harsh towards those in my care, or disrespectful to those in lawful authority?",
    "Have I neglected my duties as a citizen, or the common good?"]),
  ('You shall not kill','CCC 2258–2330',[
    "Have I harmed anyone in body or mind, or wished harm on anyone?",
    "Have I held on to anger, hatred or a refusal to forgive?",
    "Have I taken part in, encouraged or helped with an abortion or euthanasia (CCC 2270–2283)?",
    "Have I damaged my own health through excess of food, alcohol or drugs, or driven dangerously?",
    "Have I led anyone into sin by my words or example (scandal, CCC 2284–2287)?"]),
  ('You shall not commit adultery','CCC 2331–2400',[
    "Have I been faithful to my husband or wife in thought, word and deed?",
    "Have I looked at pornography or deliberately entertained impure thoughts?",
    "Have I engaged in sexual acts outside marriage?",
    "Have I treated others as objects rather than as persons?",
    "Have I been modest and chaste in the way I speak and act?"]),
  ('You shall not steal','CCC 2401–2463',[
    "Have I taken or kept anything that does not belong to me? Have I made restitution?",
    "Have I cheated an employer, employee, customer or the tax system?",
    "Have I done honest work for honest pay, and paid others fairly and on time?",
    "Have I wasted things or been careless with what belongs to others?",
    "Have I shared what I have with the poor (CCC 2443–2449)?"]),
  ('You shall not bear false witness against your neighbour','CCC 2464–2513',[
    "Have I lied, or deceived someone?",
    "Have I damaged someone's good name by gossip, detraction or calumny (CCC 2477–2479)?",
    "Have I given away secrets I should have kept?",
    "Have I flattered, boasted or been two-faced?"]),
  ('You shall not covet your neighbour\u2019s wife','CCC 2514–2533',[
    "Have I deliberately desired someone who is not my husband or wife?",
    "Have I guarded my eyes, my imagination and what I choose to watch and read?"]),
  ('You shall not covet your neighbour\u2019s goods','CCC 2534–2557',[
    "Have I been envious of what others have, or resentful of their good fortune?",
    "Have I been greedy, or set my heart too much on possessions?",
    "Have I been content and grateful for what God has given me?"]),
  ('The precepts of the Church','CCC 2041–2043',[
    "Have I attended Mass on Sundays and holy days of obligation?",
    "Have I confessed my sins at least once a year?",
    "Have I received Holy Communion at least during the Easter season?",
    "Have I kept the days of fasting and abstinence?",
    "Have I helped to provide for the needs of the Church?"]),
 ],
 'closing':[
  "When you have finished, tell God you are sorry. Sorrow that comes from love of God is called perfect contrition; sorrow that comes from other motives, such as fear of punishment, is imperfect, and both are good starting points (CCC 1451–1453).",
  "In Confession, tell the priest your sins, especially grave sins with their number as far as you can remember. He will help you if you are unsure what to say."]},
{'id':'learn-rosary','title':'About the Rosary','kind':'teaching','sections':[
  ('What it is','CCC 971, 2678, 2708',[
    "The Rosary is a prayer of the heart and of the lips together: while we say the Hail Mary, we think about events in the lives of Jesus and Mary, called the mysteries.",
    "The Catechism describes it as a prayer that developed in the Middle Ages in the West and calls it, quoting Pope Paul VI, an \u201cepitome of the whole Gospel\u201d (CCC 971, 2678)."]),
  ('How it goes','',[
    "Begin with the Sign of the Cross, the Apostles\u2019 Creed, an Our Father, three Hail Marys and a Glory Be.",
    "Then pray five decades. For each decade, name the mystery, say one Our Father, ten Hail Marys and a Glory Be.",
    "End with the Hail, Holy Queen and the Sign of the Cross."]),
  ('The mysteries','',[
    "Joyful mysteries, usually on Mondays and Saturdays: the Annunciation, the Visitation, the Nativity, the Presentation, and the Finding in the Temple.",
    "Sorrowful mysteries, usually on Tuesdays and Fridays: the Agony in the Garden, the Scourging, the Crowning with Thorns, the Carrying of the Cross, and the Crucifixion.",
    "Glorious mysteries, usually on Wednesdays and Sundays: the Resurrection, the Ascension, the Descent of the Holy Spirit, the Assumption, and the Coronation of Mary.",
    "Luminous mysteries, usually on Thursdays: the Baptism of Jesus, the Wedding at Cana, the Proclamation of the Kingdom, the Transfiguration, and the Institution of the Eucharist. Pope St John Paul II added these in 2002 in his letter Rosarium Virginis Mariae."]),
  ('When to pray it','',[
    "At any time, alone or with others. October is the month of the Rosary, and the feast of Our Lady of the Rosary is on 7 October.",
    "If a whole Rosary is too much, one decade prayed well is a good beginning."]),
 ]},
{'id':'learn-holy-days','title':'Holy days of obligation','kind':'teaching','sections':[
  ('What they are','Code of Canon Law, canons 1246–1248; CCC 2180',[
    "Sunday is the first holy day: on Sundays and other holy days of obligation, Catholics are to take part in Mass and avoid work that keeps them from worship and rest.",
    "The obligation is met by attending Mass in a Catholic rite on the day itself or on the evening before."]),
  ('Which days','',[
    "The Church\u2019s universal law lists, besides Sundays: Christmas, the Epiphany, the Ascension, the Body and Blood of Christ, Mary, Mother of God (1 January), the Immaculate Conception (8 December), the Assumption (15 August), St Joseph (19 March), Sts Peter and Paul (29 June) and All Saints (1 November).",
    "Bishops\u2019 conferences may, with the Holy See\u2019s approval, move some of these to a Sunday or remove the obligation. The rules therefore differ from country to country, and sometimes depend on the day of the week the feast falls on. Your parish or diocese will tell you which days apply where you live."]),
  ('If you cannot go','CCC 2181',[
    "A serious reason, such as illness or caring for an infant, excuses from the obligation. If you are unsure, ask a priest."]),
  ('Fasting and abstinence','Code of Canon Law, canons 1250–1253; CCC 2043',[
    "Ash Wednesday and Good Friday are days of fasting and abstinence. The law of fasting binds adults from age 18 until the beginning of their sixtieth year; the law of abstinence from meat binds from age 14 (canon 1252).",
    "Fridays through the year are days of penance. Bishops\u2019 conferences set how this is kept; in some countries it means abstaining from meat."]),
 ]},
{'id':'learn-candles','title':'Why Catholics light candles','kind':'teaching','sections':[
  ('A sign of Christ, the light','John 8:12; CCC 1243',[
    "Jesus said, \u201cI am the light of the world.\u201d At the Easter Vigil the Paschal candle is lit and carried into the dark church, and at Baptism a candle lit from it is given to the newly baptised as a sign that Christ has enlightened them."]),
  ('Votive candles','CCC 1667–1679',[
    "Lighting a candle before the Blessed Sacrament, an image of Our Lady or a saint is an old custom. The candle goes on burning after we leave, a sign of a prayer we want to continue. Such customs belong to the Church\u2019s sacramentals and popular devotions, which prepare us to receive grace and lead us to the sacraments."]),
  ('Candlemas','',[
    "On 2 February, the Presentation of the Lord, candles are traditionally blessed, recalling Simeon\u2019s words that the child Jesus is \u201ca light for revelation to the Gentiles\u201d (Luke 2:32)."]),
  ('The candle in Prayer Life','',[
    "The candle in this app is a reminder to keep praying for someone. It is not blessed and is not a sacramental, and it does not replace lighting a candle in church."]),
 ]},
]
here=os.path.dirname(os.path.abspath(__file__))
out={'version':1,'status':'awaiting priest review','pages':[]}
for p in PAGES:
    out['pages'].append({'id':p['id'],'kind':p['kind'],'title':p['title'],'intro':p.get('intro',[]),
      'sections':[{'heading':h,'refs':r,'paragraphs':ps} for h,r,ps in p['sections']],'closing':p.get('closing',[])})
json.dump(out,open(os.path.join(here,'..','..','assets','data','learn_pages.json'),'w'),ensure_ascii=False,indent=1)
md=["# Prayer Life 1.2.0: examination of conscience and teaching pages, for priest review","",
"Written for Prayer Life (not from the book the app is built on). Behind feature flags that are OFF (`FeatureFlags.examination` and `FeatureFlags.learnPages` in lib/core/feature_flags.dart); nothing below is visible in the app until a priest has reviewed it and the flags are turned on. English only. References are to the Catechism of the Catholic Church (CCC) and the 1983 Code of Canon Law.","",
"Please check: doctrinal accuracy, pastoral tone, anything missing or that should go, and whether each reference is right. Generated from tool/learn/learn_pages.py.",""]
for p in out['pages']:
    md.append(f"## {p['title']}"); md.append("")
    for x in p['intro']: md+= [x,""]
    for s in p['sections']:
        md.append(f"### {s['heading']}" + (f"  \n*{s['refs']}*" if s['refs'] else "")); md.append("")
        if p['kind']=='examination': md+= [f"- {x}" for x in s['paragraphs']]+[""]
        else:
            for x in s['paragraphs']: md+=[x,""]
    for x in p['closing']: md+=[x,""]
md+=["---","","Reviewer: ____________________  Date: __________  Approved / changes requested",""]
open('/workspace/aso/priest-review-1.2.0.md','w').write('\n'.join(md))
print(len(out['pages']), sum(len(s['paragraphs']) for p in out['pages'] for s in p['sections']))
