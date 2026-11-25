# Replacement texts, part A: Creed, Acts of Contrition, Hours, collects (Tom's decision, 25 Nov 2026 11:00 GMT).
# kind: 'OURS' = our own fresh translation of the official original named in 'basis';
#       'PD'   = traditional public-domain English wording named in 'basis'.
OURS_LATIN='Our translation from the Latin'
R={}
def add(i,text,source,basis,kind,replaced,title=None,about=None):
    R[i]=dict(text=text,source=source,basis=basis,kind=kind,replaced=replaced,title=title,about=about)

CREED=("I believe in one God, the Father Almighty, Maker of heaven and earth, and of all things visible and invisible. "
"And in one Lord Jesus Christ, the only-begotten Son of God, born of the Father before all ages; God of God, Light of Light, true God of true God; begotten, not made; of one substance with the Father; by whom all things were made. "
"Who for us men and for our salvation came down from heaven, and became incarnate by the Holy Ghost of the Virgin Mary, and was made man. "
"He was crucified also for us, suffered under Pontius Pilate, and was buried. And on the third day He rose again according to the Scriptures; and ascended into heaven, and sitteth at the right hand of the Father; and He shall come again with glory to judge the living and the dead; of whose kingdom there shall be no end. "
"And I believe in the Holy Ghost, the Lord and Giver of life, who proceedeth from the Father and the Son; who together with the Father and the Son is adored and glorified; who spoke by the Prophets. "
"And one holy, catholic and apostolic Church. I confess one baptism for the remission of sins. And I look for the resurrection of the dead, and the life of the world to come. Amen.")
add('cpl-0015',CREED,'Traditional English translation (public domain)',
 'Traditional English Nicene Creed of the pre-1970 Roman Missal (Credo in unum Deum), public domain','PD',
 'ICEL, The Roman Missal © 2010 (Creed)',
 about='Formulated at the Council of Nicaea (325 AD) and completed at the Council of Constantinople (381 AD) to defend the divinity of Christ against the Arian heresy, this is the Creed proclaimed at Sunday Mass throughout the world. The words “of one substance with the Father” (Greek homoousios) were the decisive term the Council chose to affirm that the Son is truly God, not a created being. The app gives it in the traditional English translation used before 1970, which is in the public domain; the wording said at Mass today differs in places.')

AOC=('O my God, I am heartily sorry for having offended Thee, and I detest all my sins because of Thy just punishments, but most of all because they offend Thee, my God, who art all good and deserving of all my love. I firmly resolve, with the help of Thy grace, to sin no more and to avoid the near occasions of sin. Amen.')
add('cpl-0017',AOC,'Traditional Act of Contrition (public domain)','Traditional English Act of Contrition, as cpl-0016, public domain','PD',
 'ICEL, Rite of Penance © 1974 (Act of Contrition “My God, I am sorry for my sins with all my heart…”)',
 title='Act of Contrition',
 about='The book also prints a shorter modern Act of Contrition from the Rite of Penance. That wording is copyrighted, so the app gives the traditional Act of Contrition here instead (the same text as the traditional form above). Any sincere act of contrition that expresses sorrow, the resolve to sin no more and trust in God’s mercy may be used in Confession.')
add('cpl-0250',AOC,'Traditional Act of Contrition (public domain)','Traditional English Act of Contrition, as cpl-0016, public domain','PD',
 'ICEL, Rite of Penance © 1974 (Act of Contrition)',
 title='Act of Contrition (Traditional Form)',
 about='The book prints here the modern Act of Contrition from the Order of Penance. That wording is copyrighted, so the app gives the traditional Act of Contrition instead. It expresses sorrow rooted in love of God, the firm resolve to sin no more and the help of grace, and may be used in the Sacrament and in private prayer.')

add('cpl-0135','Into Your hands, O Lord, I commend my spirit.\nYou have redeemed us, O Lord, God of truth.\nKeep us, O Lord, as the apple of Your eye; protect us under the shadow of Your wings. Save us, O Lord, while we are awake, and guard us while we sleep, that we may keep watch with Christ and rest in peace. Amen.',
 OURS_LATIN+' (Compline)','Compline: responsory “In manus tuas, Domine”, versicle “Custodi nos, Domine, ut pupillam oculi”, antiphon “Salva nos, Domine, vigilantes”','OURS',
 'ICEL, The Liturgy of the Hours © 1973–75 (Night Prayer responsory and antiphon)')
add('cpl-0297','Into Your hands, O Lord, I commend my spirit. You have redeemed us, O Lord, God of truth. Save us, O Lord, while we are awake, and guard us while we sleep, that we may keep watch with Christ and rest in peace. Amen.',
 OURS_LATIN+' (Compline)','Compline: “In manus tuas, Domine… Redemisti nos, Domine, Deus veritatis”; antiphon “Salva nos, Domine, vigilantes, custodi nos dormientes, ut vigilemus cum Christo et requiescamus in pace”','OURS',
 'ICEL, The Liturgy of the Hours © 1973–75 (Night Prayer)')
add('cpl-0574','Save us, O Lord, while we are awake, and guard us while we sleep, that we may keep watch with Christ and rest in peace.',
 OURS_LATIN+' (Compline)','Compline antiphon to the Nunc dimittis: “Salva nos, Domine, vigilantes, custodi nos dormientes, ut vigilemus cum Christo et requiescamus in pace”','OURS',
 'ICEL, The Liturgy of the Hours © 1973–75 (Night Prayer antiphon)')
GB='Glory be to the Father, and to the Son, and to the Holy Spirit: as it was in the beginning, is now, and ever shall be, world without end. Amen.'
add('cpl-0565','O God, come to my assistance.\nO Lord, make haste to help me.\n'+GB+' Alleluia.',
 'Traditional English (public domain)','Traditional “O God, come to my assistance; O Lord, make haste to help me” (Deus, in adiutorium meum intende, Ps 69/70:2) and the traditional Glory Be, as cpl-0333','PD',
 'ICEL, The Liturgy of the Hours © 1973–75 (opening verse) with the ICET/ELLC doxology')
add('cpl-0568','O God, come to my assistance.\nO Lord, make haste to help me.\nGlory be to the Father, and to the Son, and to the Holy\nSpirit…',
 'Traditional English (public domain)','As cpl-0565','PD','ICEL, The Liturgy of the Hours © 1973–75 (opening verse)')
add('cpl-0572','O God, come to my assistance.\nO Lord, make haste to help me…',
 'Traditional English (public domain)','As cpl-0565','PD','ICEL, The Liturgy of the Hours © 1973–75 (opening verse)')

END='Through our Lord Jesus Christ, Your Son, who lives and reigns with You in the unity of the Holy Spirit, God, world without end. Amen.'
END2='Who lives and reigns with You in the unity of the Holy Spirit, God, world without end. Amen.'
MR='Roman Missal (2002), '
add('cpl-0688','Grant, we beseech You, almighty God, to Your faithful this resolve: that, hastening with righteous deeds to meet Your Christ at His coming, they may be gathered at His right hand and be counted worthy to possess the heavenly kingdom. '+END,
 OURS_LATIN+' (Roman Missal)',MR+'First Sunday of Advent, collect “Da, quaesumus, omnipotens Deus, hanc tuis fidelibus voluntatem”','OURS','ICEL, The Roman Missal © 2010')
add('cpl-0691','O God, who made this most holy night shine with the brightness of the true Light, grant, we beseech You, that we who have known the mysteries of His light on earth may also delight in His joys in heaven. '+END2,
 OURS_LATIN+' (Roman Missal)',MR+'Nativity of the Lord, Mass during the Night, collect “Deus, qui hanc sacratissimam noctem”','OURS','ICEL, The Roman Missal © 2010')
add('cpl-0605','O God, who through the fruitful virginity of blessed Mary bestowed on the human race the rewards of eternal salvation, grant, we beseech You, that we may know the help of her intercession, through whom we were found worthy to receive the Author of life, our Lord Jesus Christ, Your Son. '+END2,
 OURS_LATIN+' (Roman Missal)',MR+'Solemnity of Mary, Mother of God, collect “Deus, qui salutis aeternae, beatae Mariae virginitate fecunda”','OURS','ICEL, The Roman Missal © 2010')
add('cpl-0697','Grant us, O Lord, to begin with holy fasting the service of our Christian warfare, so that, as we go out to fight against the spirits of wickedness, we may be armed with the help of self-restraint. '+END,
 OURS_LATIN+' (Roman Missal)',MR+'Ash Wednesday, collect “Concede nobis, Domine, praesidia militiae christianae sanctis inchoare ieiuniis”','OURS','ICEL, The Roman Missal © 2010')
add('cpl-0703','Almighty and eternal God, who, to give the human race an example of humility to follow, caused our Saviour to take flesh and to undergo the Cross, mercifully grant that we may learn the lesson of His patience and be found worthy to share in His Resurrection. '+END,
 OURS_LATIN+' (Roman Missal)',MR+'Palm Sunday of the Passion of the Lord, collect “Omnipotens sempiterne Deus, qui humano generi, ad imitandum humilitatis exemplum”','OURS','ICEL, The Roman Missal © 2010')
add('cpl-0706','O God, as we keep the most sacred Supper in which Your only-begotten Son, when He was about to give Himself up to death, entrusted to the Church a sacrifice new for all ages and the banquet of His love, grant us, we beseech You, to draw from so great a mystery the fullness of charity and of life. Through Christ our Lord. Amen.',
 OURS_LATIN+' (Roman Missal)',MR+'Evening Mass of the Lord’s Supper, collect “Sacratissimam, Deus, frequentantibus Cenam”','OURS','ICEL, The Roman Missal © 2010')
add('cpl-0709','Lord Jesus Christ, Son of the living God, who by the will of the Father, with the cooperation of the Holy Spirit, gave life to the world by Your death: deliver me by this Your most holy Body and Blood from all my sins and from every evil; make me always cling to Your commandments, and never let me be separated from You. Amen.',
 OURS_LATIN+' (Order of Mass)',MR+'Order of Mass, prayer before Communion “Domine Iesu Christe, Fili Dei vivi, qui ex voluntate Patris”','OURS','ICEL, The Roman Missal © 2010 (Order of Mass)',
 title='Prayer before Communion, for Good Friday',
 about='This prayer comes from the Order of Mass, where it is said quietly before Communion; it is especially suited to Good Friday, when the Church receives Communion without celebrating Mass. It places the whole redemptive work of the Cross before the soul and asks for liberation from sin and for faithfulness to Christ. The book titles it “Prayer for Good Friday”; the app names its true source.')
add('cpl-0712','Almighty and eternal God, whose only-begotten Son went down to the lower parts of the earth and rose from there in glory, mercifully grant that Your faithful, buried with Him through baptism, may by His Resurrection go forward to eternal life. '+END2,
 OURS_LATIN+' (Liturgy of the Hours)','Liturgia Horarum, Holy Saturday, collect “Omnipotens sempiterne Deus, cuius Unigenitus ad inferiora terrae descendit”','OURS','ICEL, The Liturgy of the Hours © 1973–75 (likely)',
 title='Prayer for Holy Saturday')
add('cpl-0715','O God, who on this day, through Your only-begotten Son, conquered death and opened to us the way into eternity, grant us, we beseech You, that we who celebrate the solemnity of the Lord’s Resurrection may, renewed by Your Spirit, rise up in the light of life. Through Christ our Lord. Amen.',
 OURS_LATIN+' (Roman Missal)',MR+'Easter Sunday, Mass during the Day, collect “Deus, qui hodierna die, per Unigenitum tuum, aeternitatis nobis aditum”','OURS','ICEL, The Roman Missal © 2010')
add('cpl-0718','O God, who by the mystery of today’s feast sanctify Your whole Church in every people and nation, pour out the gifts of the Holy Spirit over all the breadth of the world, and what Your divine goodness accomplished when the preaching of the Gospel first began, pour forth now also through the hearts of believers. Through Christ our Lord. Amen.',
 OURS_LATIN+' (Roman Missal)',MR+'Pentecost Sunday, Mass during the Day, collect “Deus, qui sacramento festivitatis hodiernae”','OURS','ICEL, The Roman Missal © 2010')
add('cpl-0721','O God, who declare that You dwell in upright and sincere hearts, grant that by Your grace we may become such that You will deign to make Your dwelling in us. Through Christ our Lord. Amen.',
 OURS_LATIN+' (Roman Missal)',MR+'Sixth Sunday in Ordinary Time, collect “Deus, qui te in rectis et sinceris manere pectoribus asseris”','OURS','ICEL, The Roman Missal © 2010 (adapted)',
 about='The Collect of the Sixth Sunday in Ordinary Time in the Roman Missal, given here as a sample of the Sunday prayers of Ordinary Time. It asks that by grace the faithful may become a dwelling worthy of God, who makes His home in upright and sincere hearts.')
add('cpl-0724','Almighty and eternal God, who have granted us to honour in one solemn feast the merits of all Your Saints, grant us, we beseech You, through so many intercessors, the abundance of Your mercy for which we long. Through Christ our Lord. Amen.',
 OURS_LATIN+' (Roman Missal)',MR+'All Saints, collect “Omnipotens sempiterne Deus, qui nos omnium Sanctorum tuorum merita sub una tribuisti celebritate venerari”','OURS','ICEL, The Roman Missal © 2010')
add('cpl-0728','Graciously hear our prayers, O Lord, we beseech You, that as our faith in Your Son, raised from the dead, grows stronger, so our hope may wait more firmly for the resurrection of Your servants. Through Christ our Lord. Amen.',
 OURS_LATIN+' (Roman Missal)',MR+'Commemoration of All the Faithful Departed, first Mass, collect “Preces nostras, quaesumus, Domine, benignus exaudi”','OURS','ICEL, The Roman Missal © 2010')
add('cpl-0543','O God, who among the apostolic priests raised Your servant N. to the dignity of bishop, grant, we beseech You, that he may also be joined to their company for ever. '+END,
 OURS_LATIN+' (Roman Missal)',MR+'Masses for the Dead, for a deceased Bishop, collect “Deus, qui inter apostolicos sacerdotes famulum tuum N. episcopum”','OURS','ICEL, The Roman Missal © 2010')
add('cpl-0516','O God, who under a wonderful Sacrament hast left us a memorial of Thy Passion: grant us, we beseech Thee, so to venerate the sacred mysteries of Thy Body and Blood, that we may ever feel within us the fruit of Thy redemption. Who livest and reignest with God the Father in the unity of the Holy Ghost, God, world without end. Amen.',
 'Traditional translation (public domain)','Corpus Christi collect “Deus, qui nobis sub sacramento mirabili” (St Thomas Aquinas) in the traditional English of pre-1960 missals, public domain','PD','ICEL, The Roman Missal © 2010')
add('cpl-0527','Lord, I am not worthy that Thou shouldst enter under my roof; say but the word, and my soul shall be healed.',
 'Traditional translation (public domain)','“Domine, non sum dignus” in the traditional English of pre-1970 missals (after Matthew 8:8), public domain','PD','ICEL, The Roman Missal © 2010 (Communion Rite)')
add('cpl-0173','Lord, I am not worthy that Thou shouldst enter under my roof; say but the word, and my soul shall be healed. Heal me of every spiritual wound—pride, unforgiveness, despair, and attachment to sin. Restore me to the freedom of the children of God. Amen.',
 'Traditional translation (public domain) and the book’s own words','First sentence: traditional “Domine, non sum dignus” (public domain); the rest is the book’s own wording, unchanged','PD','ICEL, The Roman Missal © 2010 (first sentence only)')
add('cpl-0693','Glory to God in the highest; and on earth peace to men of good will. Amen.',
 'Douay-Rheims Bible (public domain)','Luke 2:14, Douay-Rheims (Challoner), public domain','PD','ICEL, The Roman Missal © 2010 (Gloria, first line)')
add('cpl-0692','Recognise, O Christian, your dignity, and, having been made a sharer in the divine nature, do not return by unworthy conduct to your former baseness. Remember of what Head and of what Body you are a member. Recall that you have been rescued from the power of darkness and brought over into the light and kingdom of God. Amen.',
 OURS_LATIN+' (St Leo the Great)','St Leo the Great, Sermon 21 (1 on the Nativity), 3: “Agnosce, o christiane, dignitatem tuam”','OURS','ICEL, The Liturgy of the Hours © 1973–75 (Office of Readings, Christmas)')
add('cpl-0181','Go forth, Christian soul, from this world, in the name of God the Father almighty, who created you; in the name of Jesus Christ, the Son of the living God, who suffered for you; in the name of the Holy Spirit, who was poured out upon you. May your place be in peace this day, and your dwelling in holy Zion, with the holy Mother of God, the Virgin Mary, with blessed Joseph, and with all the Angels and Saints of God. Through Christ our Lord. Amen.',
 OURS_LATIN+' (Commendation of the Dying)','Ordo unctionis infirmorum (1972) and Rituale Romanum, commendation of the dying: “Proficiscere, anima christiana, de hoc mundo”','OURS','ICEL, Pastoral Care of the Sick © 1982 (Commendation of the Dying)')
add('cpl-0627','Come to his/her aid, you Saints of God;\nhasten to meet him/her, you Angels of the Lord,\nreceiving his/her soul and offering it in the sight of the Most\nHigh.\nMay Christ, who called you, receive you, and may the Angels lead you into Abraham’s bosom.',
 OURS_LATIN+' (funeral responsory)','Funeral rite, responsory “Subvenite, Sancti Dei, occurrite, Angeli Domini”','OURS','ICEL, Order of Christian Funerals © 1985',
 title='Subvenite: Come to His/Her Aid, Saints of God (funeral responsory)',
 about='The ancient responsory “Subvenite”, sung or recited in the Church’s funeral rites as the body is received or at the final commendation. It invokes the communion of saints and the angels, echoing the parable of Lazarus (Luke 16:22) and the Church’s belief that the faithful are welcomed into the company of the blessed. The app gives its own translation from the Latin.')
