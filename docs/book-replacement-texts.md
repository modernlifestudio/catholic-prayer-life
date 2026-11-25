**STATUS: FINAL** (25 Nov 2026, 13:05 GMT). **Checked (automated) 25 Nov 2026, 13:20–14:00 GMT:** every fresh translation was compared word for word with a published original found online, back-translated and checked for fidelity; fixes and sources are logged in `prayer-life-1.2.0-translation-verification-log.md` (copy in docs/). This was an automated check, not a human one. Every chapter of the book has now been screened, and this list is complete: the book and the app use exactly the same replacement texts listed here. The proofreading points under Caveats still apply before printing.

# Catholic Prayer Life: replacement texts for the book and app (FINAL)

Written Wed 25 Nov 2026, Europe/London (GMT), on branch release/1.2. Tom’s decisions: (11:00 GMT) replace the ICEL texts, the other publishers’ texts, the Book of Blessings and funeral-rite texts and modern copyrighted Bible translations with a faithful fresh translation from the official original or a traditional public-domain version, and treat any text whose owner cannot be traced as copyrighted; (12:35 GMT) the printed book uses the same replacement texts as the app, the Creeds are the traditional pre-1970 English (in the book and the app), and the Divine Mercy wording of the Marian Fathers’ translation and the uncertain items are replaced.

**How to use this file:** each entry gives the prayer id, the printed page in the current book (PDF page in brackets), the printed title, what the printed text was, and the replacement text to print. The app (release/1.2, not yet built or released) already uses these texts, and the book is to print the same wording. Source of truth: `tool/replacements/replacements_a.py`, `replacements_b.py` and `replacements_c.py`.

**Covered by Tom’s 12:35 instructions (quick index):**
- **Creeds (traditional pre-1970 English):** Apostles’ Creed cpl-0014 (Baltimore Catechism 1891 wording, checked against two printings today) and Nicene Creed cpl-0015 (pre-1970 hand-missal wording, compared today with three printings of the 1962 Ordinary; hand missals differ slightly among themselves). The app’s own library Creeds use the same wording.
- **Divine Mercy (Marian Fathers’ wording):** cpl-0258, 0259 and 0363 (Chaplet words, our translation from the Polish of Diary 476, checked today against the Polish text), cpl-0509 (Diary 163, our translation from the Polish), cpl-0002 and 0361 (Trisagion, our translation from the Greek, replacing the Diary’s “Holy Mighty One, Holy Immortal One”), and the Diary 950 prayer listed under other publishers. The app’s library Chaplet of Divine Mercy uses our translation from the Polish. “Jesus, I trust in You” is kept as a three-word phrase.
- **Uncertain items:** the six that awaited a decision (cpl-0123, 0335, 0393, 0515, 0580, 0585), and every prayer whose author, translator or attribution could not be traced, including cpl-0029, 0499, 0503, 0508, 0533, 0537 and 0551 (Faith chapter and Strength chapter, replaced 25 Nov), all treated as copyrighted.
- **App-only texts outside the book:** the library Apostles’ Creed (traditional pre-1970), the Suscipe (our translation from the Spanish) and the Chaplet of Divine Mercy (our translation from the Polish).

**Caveats (please read):**
- Fresh translations were made by us from the Latin (or Polish, Spanish, French, Church Slavonic, Umbrian) original. On 25 Nov every one was compared by an automated check with a published original found online (Missale Romanum 2002 and 1962, Liturgia Horarum, Rituale Romanum, the Catechism, Faustina’s Dzienniczek, Foucauld, Thérèse, Ignatius, Teresa, John of the Cross, Francis); see the verification log. A human Latin-literate proofread before printing is still advisable.
- Endings: where the Latin collect ends with the long conclusion (“Per Dominum nostrum…”), several texts use the short ending “Through Christ our Lord. Amen.” This is a deliberate devotional convention for private prayer, not a translation error.
- Short liturgical formulas translate almost the same way whoever translates them; resemblance to the ICEL or Marian Fathers wording in a few phrases is unavoidable and is not copying.
- Where the printed prayer was written in English by a publisher and has no Latin original (several Book of Blessings prayers, Catholic Charities, Pope Francis, Pope Leo XIV, the bishops’ conference prayer, the Faustina Diary 950 prayer, Thomas Merton, the Sisters of Life’s Litany of Trust, St Teresa of Calcutta, Mother Angelica, and modern prayers wrongly or untraceably attributed to older saints), I could not translate an original, so the replacement is a different traditional prayer or Scripture passage for the same need. Each note says so, and the titles were changed where the old title no longer fits.
- Douay-Rheims quotations were checked word for word against the 1899 American edition (eBible.org engDRA, public domain); gaps inside a verse are marked with “…”.
- Other traditional public-domain wording (the traditional Act of Contrition, old missal prayers) is quoted from the standard texts and should be proofread against a printed copy.
- Not legal advice.

**Not replaced:** none. Every text found to be copyrighted, or whose owner could not be traced, is replaced.


## ICEL texts (Roman Missal, Liturgy of the Hours, Rite of Penance, Pastoral Care of the Sick, Order of Christian Funerals, Book of Blessings) (43)

### cpl-0014 · printed p. 14 (PDF p. 24) · Essential prayers › 1. The Apostles’ Creed

- **Printed title:** 1. The Apostles’ Creed
- **Printed text was:** ICEL, The Roman Missal © 2010 (Apostles’ Creed)
- **Replacement:** Traditional public-domain wording. Traditional English Apostles’ Creed used before 1970, as printed in the Baltimore Catechism (1891), public domain.
- **Credit line in the app:** Traditional English translation (public domain)

```text
I believe in God, the Father Almighty,
Creator of heaven and earth; and in Jesus Christ, His only Son, our Lord; who was conceived by the Holy Ghost, born of the Virgin Mary, suffered under Pontius Pilate, was crucified; died, and was buried. He descended into hell; the third day He arose again from the dead; He ascended into heaven, sitteth at the right hand of God, the Father Almighty; from thence He shall come to judge the living and the dead. I believe in the Holy Ghost, the Holy Catholic Church, the communion of Saints, the forgiveness of sins, the resurrection of the body, and the life everlasting. Amen.
```

**New note (“About this prayer”):** The baptismal creed of the Church of Rome, said at the start of the Rosary and at Baptism. The app gives it in the traditional English used before 1970, which is in the public domain; the wording said at Mass today differs in places.

### cpl-0015 · printed p. 16 (PDF p. 26) · Essential prayers › 1. The Nicene Creed

- **Printed title:** 1. The Nicene Creed
- **Printed text was:** ICEL, The Roman Missal © 2010 (Creed)
- **Replacement:** Traditional public-domain wording. Traditional English Nicene Creed of the pre-1970 Roman Missal (Credo in unum Deum), public domain.
- **Credit line in the app:** Traditional English translation (public domain)

```text
I believe in one God, the Father Almighty, Maker of heaven and earth, and of all things visible and invisible. And in one Lord Jesus Christ, the only-begotten Son of God, born of the Father before all ages; God of God, Light of Light, true God of true God; begotten, not made; of one substance with the Father; by whom all things were made. Who for us men and for our salvation came down from heaven, and became incarnate by the Holy Ghost of the Virgin Mary, and was made man. He was crucified also for us, suffered under Pontius Pilate, and was buried. And on the third day He rose again according to the Scriptures; and ascended into heaven, and sitteth at the right hand of the Father; and He shall come again with glory to judge the living and the dead; of whose kingdom there shall be no end. And I believe in the Holy Ghost, the Lord and Giver of life, who proceedeth from the Father and the Son; who together with the Father and the Son is adored and glorified; who spoke by the Prophets. And one holy, catholic and apostolic Church. I confess one baptism for the remission of sins. And I look for the resurrection of the dead, and the life of the world to come. Amen.
```

**New note (“About this prayer”):** Formulated at the Council of Nicaea (325 AD) and completed at the Council of Constantinople (381 AD) to defend the divinity of Christ against the Arian heresy, this is the Creed proclaimed at Sunday Mass throughout the world. The words “of one substance with the Father” (Greek homoousios) were the decisive term the Council chose to affirm that the Son is truly God, not a created being. The app gives it in the traditional English translation used before 1970, which is in the public domain; the wording said at Mass today differs in places.

### cpl-0017 · printed p. 18 (PDF p. 28) · Essential prayers › The Act of Contrition

- **Printed title:** Act of Contrition (Short Form)
- **New title:** Act of Contrition
- **Printed text was:** ICEL, Rite of Penance © 1974 (Act of Contrition “My God, I am sorry for my sins with all my heart…”)
- **Replacement:** Traditional public-domain wording. Traditional English Act of Contrition, as cpl-0016, public domain.
- **Credit line in the app:** Traditional Act of Contrition (public domain)

```text
O my God, I am heartily sorry for having offended Thee, and I detest all my sins because of Thy just punishments, but most of all because they offend Thee, my God, who art all good and deserving of all my love. I firmly resolve, with the help of Thy grace, to sin no more and to avoid the near occasions of sin. Amen.
```
- **For the book:** Drop the ICEL short form (“My God, I am sorry for my sins with all my heart…”, Rite of Penance © 1974) and print the traditional Act of Contrition below in its place, under the title “Act of Contrition”.

**New note (“About this prayer”):** The book also prints a shorter modern Act of Contrition from the Rite of Penance. That wording is copyrighted, so the app gives the traditional Act of Contrition here instead (the same text as the traditional form above). Any sincere act of contrition that expresses sorrow, the resolve to sin no more and trust in God’s mercy may be used in Confession.

### cpl-0078 · printed p. 86 (PDF p. 96) · Strength, Courage and Endurance › 19. Prayer for Daily Faithfulness

- **Printed title:** The Universal Prayer (Pope Clement XI)
- **Printed text was:** ICEL, The Roman Missal © 2010 (Preparation for Mass, Universal Prayer attributed to Pope Clement XI); the printed wording follows the ICEL translation
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Oratio universalis attributed to Pope Clement XI (1721), verses “Offero tibi, Domine, cogitanda…”, “Volo quidquid vis…”, “Fac, Domine, ut sim in oratione attentus…” and “Curem habere innocentiam interiorem…”.
- **Credit line in the app:** Our translation from the Latin (Oratio universalis)

```text
I offer you, Lord, what I shall think, that it may be directed to you; what I shall say, that it may be about you; what I shall do, that it may be according to you; what I shall bear, that it may be for your sake. I will whatever you will; I will it because you will it, in the way you will it, for as long as you will it. Grant, Lord, that I may be attentive in prayer, sober at table, diligent in my duties and firm in my resolve. May I take care to keep innocence within, modesty without, an example in my conduct and a well-ordered life.
```

**New note (“About this prayer”):** Part of the Universal Prayer, a prayer for every need of the Christian life attributed to Pope Clement XI and long printed in missals for use before or after Mass. The book’s wording follows the copyrighted ICEL translation, so the app gives its own translation of the same verses from the Latin.

### cpl-0135 · printed p. 140 (PDF p. 150) · MENTAL AND EMOTIONAL WELLBEING PRAYERS › Prayer for Better Sleep

- **Printed title:** Short Compline Invocation for Sleep
- **Printed text was:** ICEL, The Liturgy of the Hours © 1973–75 (Night Prayer responsory and antiphon)
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Compline: responsory “In manus tuas, Domine”, versicle “Custodi nos, Domine, ut pupillam oculi”, antiphon “Salva nos, Domine, vigilantes”.
- **Credit line in the app:** Our translation from the Latin (Compline)

```text
Into Your hands, O Lord, I commend my spirit.
You have redeemed us, O Lord, God of truth.
Keep us, O Lord, as the apple of Your eye; protect us under the shadow of Your wings. Save us, O Lord, while we are awake, and guard us while we sleep, that we may keep watch with Christ and rest in peace. Amen.
```

### cpl-0139 · printed p. 144 (PDF p. 154) · HEALING PRAYERS › Prayer for Physical Healing

- **Printed title:** Prayer for Physical Healing
- **Printed text was:** ICEL, Book of Blessings © 1987 (Order for the Blessing of the Sick)
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Rituale Romanum (1614, editio typica 1952), visitation of the sick, prayer “Respice, Domine, famulum tuum in infirmitate sui corporis laborantem”.
- **Credit line in the app:** Our translation from the Latin (Roman Ritual)

```text
Look down, O Lord, upon Your servant N., who is suffering in bodily sickness, and refresh the soul that You created, so that, amended by chastisements, it may at once feel itself saved by Your healing. Through Christ our Lord. Amen.
```

**New note (“About this prayer”):** An ancient prayer for the sick from the Roman Ritual, said when visiting someone who is ill. It asks God to look on the sick person, to refresh the soul He created, and to let the trial of sickness lead to healing. The book prints a prayer from the Book of Blessings here; its English wording is copyrighted, so the app gives this traditional prayer in its own translation from the Latin.

### cpl-0173 · printed p. 160 (PDF p. 170) · HEALING PRAYERS › Prayer for Spiritual Healing

- **Printed title:** Act of Spiritual Healing
- **Printed text was:** ICEL, The Roman Missal © 2010 (first sentence only)
- **Replacement:** Traditional public-domain wording. First sentence: traditional “Domine, non sum dignus” (public domain); the rest is the book’s own wording, unchanged.
- **Credit line in the app:** Traditional translation (public domain) and the book’s own words

```text
Lord, I am not worthy that Thou shouldst enter under my roof; say but the word, and my soul shall be healed. Heal me of every spiritual wound—pride, unforgiveness, despair, and attachment to sin. Restore me to the freedom of the children of God. Amen.
```

### cpl-0175 · printed p. 161 (PDF p. 171) · HEALING PRAYERS › Prayer for Healing from Addiction

- **Printed title:** Blessing for a Person Suffering from Addiction
- **New title:** Prayer for a Person Suffering from Addiction
- **Printed text was:** ICEL/USCCB, Book of Blessings © 1987 (Blessing of a Person Suffering from Addiction)
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Rituale Romanum (1614, editio typica 1952), prayers for the sick, “Deus, infirmitatis humanae singulare praesidium” (Ordo ad visitandum infirmos; the same prayer, in the plural, is the post-communion of the Mass for the sick).
- **Credit line in the app:** Our translation from the Latin (Roman Ritual)

```text
O God, the singular protection of human weakness, show the power of Your help upon Your servant N., that, aided by Your mercy, he/she may be found worthy to be restored safe and sound to Your holy Church. Through Christ our Lord. Amen.
```

**New note (“About this prayer”):** The book prints the Book of Blessings prayer for a person suffering from addiction; its English wording is copyrighted and it has no Latin original. The app gives instead the Church’s ancient prayer for those who are sick or weak, from the Roman Ritual, in its own translation from the Latin. Pray it naming the person who is struggling, together with those who care for them.

### cpl-0181 · printed p. 164 (PDF p. 174) · HEALING PRAYERS › Prayer for the Dying

- **Printed title:** Traditional Prayer for the Dying
- **Printed text was:** ICEL, Pastoral Care of the Sick © 1982 (Commendation of the Dying)
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Ordo unctionis infirmorum (1972) and Rituale Romanum, commendation of the dying: “Proficiscere, anima christiana, de hoc mundo”.
- **Credit line in the app:** Our translation from the Latin (Commendation of the Dying)

```text
Go forth, Christian soul, from this world, in the name of God the Father almighty, who created you; in the name of Jesus Christ, the Son of the living God, who suffered for you; in the name of the Holy Spirit, who was poured out upon you. May your place be in peace this day, and your dwelling with God in holy Zion, with the holy Mother of God, the Virgin Mary, with blessed Joseph, and with all the Angels and Saints of God. Amen.
```

### cpl-0214 · printed p. 181 (PDF p. 191) · GUIDANCE AND WISDOM PRAYERS › Prayer Before Moving Home

- **Printed title:** Prayer from the Blessing of a New Home (Book of Blessings)
- **New title:** Blessing of a Home (Roman Ritual)
- **Printed text was:** ICEL, Book of Blessings © 1987 (Blessing of a New Home)
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Rituale Romanum (1614, editio typica 1952), blessing of homes, “Benedic, Domine Deus omnipotens, domum istam”.
- **Credit line in the app:** Our translation from the Latin (Roman Ritual)

```text
Bless, O Lord God almighty, this home, that in it there may be health, purity, the strength of victory, humility, goodness and gentleness, the fulfilment of the law, and thanksgiving to God the Father, and to the Son, and to the Holy Spirit; and may this blessing remain upon this home and upon all who live in it. Through Christ our Lord. Amen.
```

**New note (“About this prayer”):** The traditional blessing of a home from the Roman Ritual, fitting before moving into a new home. It asks that the house may be filled with health, purity, humility, goodness and thanksgiving, and that God’s blessing may remain on all who live there. The book prints a Book of Blessings prayer here; its English wording is copyrighted, so the app gives this traditional blessing in its own translation from the Latin.

### cpl-0250 · printed p. 199 (PDF p. 209) · FORGIVENESS AND MERCY PRAYERS › Prayer for Forgiveness

- **Printed title:** Modern Act of Contrition (from the Order of Penance)
- **New title:** Act of Contrition (Traditional Form)
- **Printed text was:** ICEL, Rite of Penance © 1974 (Act of Contrition)
- **Replacement:** Traditional public-domain wording. Traditional English Act of Contrition, as cpl-0016, public domain.
- **Credit line in the app:** Traditional Act of Contrition (public domain)

```text
O my God, I am heartily sorry for having offended Thee, and I detest all my sins because of Thy just punishments, but most of all because they offend Thee, my God, who art all good and deserving of all my love. I firmly resolve, with the help of Thy grace, to sin no more and to avoid the near occasions of sin. Amen.
```
- **For the book:** Drop the ICEL Rite of Penance form and print the traditional Act of Contrition below in its place.

**New note (“About this prayer”):** The book prints here the modern Act of Contrition from the Order of Penance. That wording is copyrighted, so the app gives the traditional Act of Contrition instead. It expresses sorrow rooted in love of God, the firm resolve to sin no more and the help of grace, and may be used in the Sacrament and in private prayer.

### cpl-0297 · printed p. 220 (PDF p. 230) · PROTECTION PRAYERS › Evening Prayer for Protection

- **Printed title:** Traditional Evening Aspiration (from Compline)
- **Printed text was:** ICEL, The Liturgy of the Hours © 1973–75 (Night Prayer)
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Compline: “In manus tuas, Domine… Redemisti nos, Domine, Deus veritatis”; antiphon “Salva nos, Domine, vigilantes, custodi nos dormientes, ut vigilemus cum Christo et requiescamus in pace”.
- **Credit line in the app:** Our translation from the Latin (Compline)

```text
Into Your hands, O Lord, I commend my spirit. You have redeemed us, O Lord, God of truth. Save us, O Lord, while we are awake, and guard us while we sleep, that we may keep watch with Christ and rest in peace. Amen.
```

### cpl-0325 · printed p. 232 (PDF p. 242) · PROTECTION PRAYERS › Prayer for the Home

- **Printed title:** Blessing Prayer for the Home
- **Printed text was:** ICEL, Book of Blessings © 1987 (Blessing of a Home)
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Rituale Romanum (1614, editio typica 1952), blessing of a house and the Asperges, prayer “Exaudi nos, Domine sancte, Pater omnipotens, aeterne Deus”.
- **Credit line in the app:** Our translation from the Latin (Roman Ritual)

```text
Hear us, holy Lord, almighty Father, eternal God, and be pleased to send Your holy Angel from heaven to guard, cherish, protect, visit and defend all who dwell in this house. Through Christ our Lord. Amen.
```

**New note (“About this prayer”):** A traditional prayer of the Roman Ritual, said at the blessing of a house and after the sprinkling with holy water at Sunday Mass in the older rite. It asks God to send His holy Angel to guard and defend all who live in the home. The book prints a Book of Blessings prayer here; its English wording is copyrighted, so the app gives this traditional prayer in its own translation from the Latin.

### cpl-0424 · printed p. 281 (PDF p. 291) · Family and Relationships › Prayer for Adoption

- **Printed title:** Prayer of Blessing for Parents and an Adopted
- **New title:** Prayer to the Holy Family for an Adoptive Family
- **Printed text was:** ICEL, Book of Blessings © 1987 (Blessing of Parents and an Adopted Child)
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Roman Missal (1962), Feast of the Holy Family, collect “Domine Iesu Christe, qui Mariae et Ioseph subditus”.
- **Credit line in the app:** Our translation from the Latin (Roman Missal)

```text
O Lord Jesus Christ, who, being subject to Mary and Joseph, consecrated family life by Your ineffable virtues, grant that we, with the help of them both, may be taught by the example of Your Holy Family and may come to share its everlasting fellowship. Who live and reign with God the Father in the unity of the Holy Spirit, God, world without end. Amen.
```

**New note (“About this prayer”):** The book prints the Book of Blessings prayer for parents and an adopted child; its English wording is copyrighted. The app gives instead the traditional Collect of the Feast of the Holy Family, in its own translation from the Latin: Jesus Himself grew up in the care of Joseph, His foster father, which makes this prayer especially fitting for a family formed by adoption.

### cpl-0516 · printed p. 333 (PDF p. 343) · FAITH AND SPIRITUAL GROWTH PRAYERS › Prayer Before Mass

- **Printed title:** Prayer before Mass (traditional)
- **Printed text was:** ICEL, The Roman Missal © 2010
- **Replacement:** Traditional public-domain wording. Corpus Christi collect “Deus, qui nobis sub sacramento mirabili” (St Thomas Aquinas) in the traditional English of pre-1960 missals, public domain.
- **Credit line in the app:** Traditional translation (public domain)

```text
O God, who under a wonderful Sacrament hast left us a memorial of Thy Passion: grant us, we beseech Thee, so to venerate the sacred mysteries of Thy Body and Blood, that we may ever feel within us the fruit of Thy redemption. Who livest and reignest with God the Father in the unity of the Holy Ghost, God, world without end. Amen.
```

### cpl-0517 · printed p. 333 (PDF p. 343) · FAITH AND SPIRITUAL GROWTH PRAYERS › Prayer After Mass

- **Printed title:** Prayer of St. Thomas Aquinas after Mass
- **Printed text was:** ICEL, Roman Missal (Prayers after Mass, Prayer of St Thomas Aquinas); the printed wording follows the ICEL translation
- **Replacement:** Fresh translation from the original (ours, may be used in the book). St Thomas Aquinas (1225–1274), thanksgiving after Mass, “Gratias tibi ago, Domine sancte, Pater omnipotens, aeterne Deus”.
- **Credit line in the app:** Our translation from the Latin (St Thomas Aquinas)

```text
I give you thanks, holy Lord, Father almighty, eternal God, who, not for any merit of mine but solely out of the kindness of your mercy, have been pleased to feed me, a sinner and your unworthy servant, with the precious Body and Blood of your Son, our Lord Jesus Christ. And I pray that this holy communion may not be for me a guilt deserving punishment, but a saving plea for pardon… Through Christ our Lord. Amen.
```

**New note (“About this prayer”):** The opening of St Thomas Aquinas’ thanksgiving after Mass, printed in the Roman Missal among the priest’s prayers after Mass. The book’s wording follows the copyrighted ICEL translation, so the app gives its own translation of the Latin.

### cpl-0527 · printed p. 340 (PDF p. 350) · FAITH AND SPIRITUAL GROWTH PRAYERS › Prayer Before Receiving Holy Communion

- **Printed title:** Act of Humility
- **Printed text was:** ICEL, The Roman Missal © 2010 (Communion Rite)
- **Replacement:** Traditional public-domain wording. “Domine, non sum dignus” in the traditional English of pre-1970 missals (after Matthew 8:8), public domain.
- **Credit line in the app:** Traditional translation (public domain)

```text
Lord, I am not worthy that Thou shouldst enter under my roof; say but the word, and my soul shall be healed.
```

### cpl-0543 · printed p. 349 (PDF p. 359) · FAITH AND SPIRITUAL GROWTH PRAYERS › Prayer for Bishops

- **Printed title:** Collect for a Deceased Bishop (Roman Missal)
- **Printed text was:** ICEL, The Roman Missal © 2010
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Roman Missal (2002), Masses for the Dead, for a deceased Bishop, collect “Deus, qui inter apostolicos sacerdotes famulum tuum N. episcopum”.
- **Credit line in the app:** Our translation from the Latin (Roman Missal)

```text
O God, who among the apostolic priests raised Your servant N. to the dignity of bishop, grant, we beseech You, that he may also be joined to their company for ever. Through our Lord Jesus Christ, Your Son, who lives and reigns with You in the unity of the Holy Spirit, God, world without end. Amen.
```

### cpl-0550 · printed p. 354 (PDF p. 364) · FAITH AND SPIRITUAL GROWTH PRAYERS › Prayer for Religious Sisters and Brothers

- **Printed title:** Prayer for Religious
- **New title:** Prayer for Religious (Matthew 19)
- **Printed text was:** ICEL, Roman Missal (Mass for Religious, collect); the printed wording follows the ICEL translation
- **Replacement:** Traditional public-domain wording. Matthew 19:21, 29, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
If thou wilt be perfect, go sell what thou hast, and give to the poor, and thou shalt have treasure in heaven: and come follow me. And every one that hath left house, or brethren, or sisters, or father, or mother, or wife, or children, or lands for my name’s sake, shall receive an hundredfold, and shall possess life everlasting.
```

**New note (“About this prayer”):** Christ’s call to leave everything and follow Him, and His promise to those who do, the root of religious life. The book’s prayer follows the copyrighted ICEL translation of the Missal, so the app gives these words of Christ instead.

### cpl-0553 · printed p. 356 (PDF p. 366) · FAITH AND SPIRITUAL GROWTH PRAYERS › Prayer for Missionaries

- **Printed title:** Prayer of Blessing for Missionaries (Book of Blessings)
- **New title:** Prayer for Missionaries (Roman Missal)
- **Printed text was:** ICEL, Book of Blessings © 1987 (Blessing of Missionaries)
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Roman Missal (1962), votive Mass for the Propagation of the Faith, collect “Deus, qui omnes homines vis salvos fieri”.
- **Credit line in the app:** Our translation from the Latin (Roman Missal)

```text
O God, who will all men to be saved and to come to the knowledge of the truth, send, we beseech You, labourers into Your harvest, and grant them to speak Your word with all confidence, that Your word may run and be glorified, and all nations may know You, the only true God, and Him whom You have sent, Jesus Christ, Your Son, our Lord. Who lives and reigns with You in the unity of the Holy Spirit, God, world without end. Amen.
```

**New note (“About this prayer”):** The traditional Collect of the Mass for the Propagation of the Faith, drawn from 1 Timothy 2:4, Matthew 9:38 and 2 Thessalonians 3:1. It asks God to send labourers into His harvest and to give them confidence in proclaiming His word. The book prints a Book of Blessings prayer here; its English wording is copyrighted, so the app gives this traditional prayer in its own translation from the Latin.

### cpl-0565 · printed p. 363 (PDF p. 373) · THE CHRISTIAN LIFE PRAYERS › Morning Prayer

- **Printed title:** Opening of Morning Prayer (Liturgy of the Hours)
- **Printed text was:** ICEL, The Liturgy of the Hours © 1973–75 (opening verse) with the ICET/ELLC doxology
- **Replacement:** Traditional public-domain wording. Traditional “O God, come to my assistance; O Lord, make haste to help me” (Deus, in adiutorium meum intende, Ps 69/70:2) and the traditional Glory Be, as cpl-0333.
- **Credit line in the app:** Traditional English (public domain)

```text
O God, come to my assistance.
O Lord, make haste to help me.
Glory be to the Father, and to the Son, and to the Holy Spirit: as it was in the beginning, is now, and ever shall be, world without end. Amen. Alleluia.
```

### cpl-0568 · printed p. 365 (PDF p. 375) · THE CHRISTIAN LIFE PRAYERS › Evening Prayer

- **Printed title:** Opening of Evening Prayer (Liturgy of the Hours)
- **Printed text was:** ICEL, The Liturgy of the Hours © 1973–75 (opening verse)
- **Replacement:** Traditional public-domain wording. As cpl-0565.
- **Credit line in the app:** Traditional English (public domain)

```text
O God, come to my assistance.
O Lord, make haste to help me.
Glory be to the Father, and to the Son, and to the Holy
Spirit…
```

### cpl-0572 · printed p. 367 (PDF p. 377) · THE CHRISTIAN LIFE PRAYERS › Prayer at Noon

- **Printed title:** Daytime Prayer Opening (Liturgy of the Hours)
- **Printed text was:** ICEL, The Liturgy of the Hours © 1973–75 (opening verse)
- **Replacement:** Traditional public-domain wording. As cpl-0565.
- **Credit line in the app:** Traditional English (public domain)

```text
O God, come to my assistance.
O Lord, make haste to help me…
```

### cpl-0574 · printed p. 368 (PDF p. 378) · THE CHRISTIAN LIFE PRAYERS › Prayer Before Sleep

- **Printed title:** Night Prayer Antiphon (Compline)
- **Printed text was:** ICEL, The Liturgy of the Hours © 1973–75 (Night Prayer antiphon)
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Compline antiphon to the Nunc dimittis: “Salva nos, Domine, vigilantes, custodi nos dormientes, ut vigilemus cum Christo et requiescamus in pace”.
- **Credit line in the app:** Our translation from the Latin (Compline)

```text
Save us, O Lord, while we are awake, and guard us while we sleep, that we may keep watch with Christ and rest in peace.
```

### cpl-0604 · printed p. 384 (PDF p. 394) · THE CHRISTIAN LIFE PRAYERS › Prayer for the New Year

- **Printed title:** Prayer for the New Year (USCCB)
- **New title:** Prayer of Thanksgiving at the New Year (Roman Missal)
- **Printed text was:** USCCB/ICEL, Book of Blessings © 1987 (New Year prayer)
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Roman Missal (1962), prayer of thanksgiving “Deus, cuius misericordiae non est numerus” (traditionally said with the Te Deum on 31 December).
- **Credit line in the app:** Our translation from the Latin (Roman Missal)

```text
O God, whose mercies are without number and whose goodness is an infinite treasure, we give thanks to Your most gracious majesty for the gifts You have bestowed, always beseeching Your clemency, that as You grant the petitions of those who ask You, You will not forsake them but will prepare them for the rewards to come. Through Christ our Lord. Amen.
```

**New note (“About this prayer”):** The traditional prayer of thanksgiving from the Roman Missal, said with the Te Deum at the end of the civil year and fitting for the New Year. It thanks God for gifts received and asks Him to prepare us for the rewards to come. The book prints a New Year prayer published by the US bishops; its wording is copyrighted, so the app gives this traditional prayer in its own translation from the Latin.

### cpl-0605 · printed p. 384 (PDF p. 394) · THE CHRISTIAN LIFE PRAYERS › Prayer for the New Year

- **Printed title:** Collect of Mary, Mother of God
- **Printed text was:** ICEL, The Roman Missal © 2010
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Roman Missal (2002), Solemnity of Mary, Mother of God, collect “Deus, qui salutis aeternae, beatae Mariae virginitate fecunda”.
- **Credit line in the app:** Our translation from the Latin (Roman Missal)

```text
O God, who through the fruitful virginity of blessed Mary bestowed on the human race the rewards of eternal salvation, grant, we beseech You, that we may experience her interceding for us, through whom we were found worthy to receive the Author of life, our Lord Jesus Christ, Your Son. Who lives and reigns with You in the unity of the Holy Spirit, God, world without end. Amen.
```

### cpl-0627 · printed p. 399 (PDF p. 409) · TIMES OF LOSS PRAYERS › Prayer at a Funeral

- **Printed title:** Saints of God, Come to His/Her Aid (Order of Christian Funerals)
- **New title:** Subvenite: Come to His/Her Aid, Saints of God (funeral responsory)
- **Printed text was:** ICEL, Order of Christian Funerals © 1985
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Funeral rite, responsory “Subvenite, Sancti Dei, occurrite, Angeli Domini”.
- **Credit line in the app:** Our translation from the Latin (funeral responsory)

```text
Come to his/her aid, you Saints of God;
hasten to meet him/her, you Angels of the Lord,
receiving his/her soul and offering it in the sight of the Most
High.
May Christ, who called you, receive you, and may the Angels lead you into Abraham’s bosom.
```

**New note (“About this prayer”):** The ancient responsory “Subvenite”, sung or recited in the Church’s funeral rites as the body is received or at the final commendation. It invokes the communion of saints and the angels, echoing the parable of Lazarus (Luke 16:22) and the Church’s belief that the faithful are welcomed into the company of the blessed. The app gives its own translation from the Latin.

### cpl-0642 · printed p. 409 (PDF p. 419) · SOCIETY AND THE WORLD PRAYERS › Prayer for Justice

- **Printed title:** Prayer against Oppression (Book of Blessings)
- **New title:** Prayer in Affliction and Oppression (Roman Missal)
- **Printed text was:** ICEL, Book of Blessings © 1987 (prayer for victims of crime or oppression)
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Roman Missal (1962), Mass in any tribulation, collect “Ne despicias, omnipotens Deus, populum tuum in afflictione clamantem”.
- **Credit line in the app:** Our translation from the Latin (Roman Missal)

```text
Despise not, O almighty God, Your people who cry out in their affliction, but for the glory of Your name be appeased and come to the help of those in distress. Through Christ our Lord. Amen.
```

**New note (“About this prayer”):** A traditional Collect from the Roman Missal for any time of tribulation. It asks God not to turn away from His people when they cry out under affliction, and to come to the help of all who suffer. The book prints a Book of Blessings prayer here; its English wording is copyrighted, so the app gives this traditional prayer in its own translation from the Latin.

### cpl-0650 · printed p. 414 (PDF p. 424) · SOCIETY AND THE WORLD PRAYERS › Prayer for the Homeless

- **Printed title:** Prayer for Those without a Home
- **New title:** Psalm for Those without a Home (Psalm 146)
- **Printed text was:** Catholic Charities USA (adapted from the Roman Missal, ICEL © 2010)
- **Replacement:** Traditional public-domain wording. Psalm 145:7–9 (Hebrew numbering 146), Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
The Lord looseth them that are fettered: the Lord enlighteneth the blind. The Lord lifteth up them that are cast down: the Lord loveth the just. The Lord keepeth the strangers, he will support the fatherless and the widow. (Psalm 145(146):7–9)
```

**New note (“About this prayer”):** These verses of Psalm 146 praise the God who lifts up those who are cast down and keeps the stranger, the fatherless and the widow. They make a fitting prayer for all who have no home of their own, and a reminder of our duty to help them. The book prints a prayer from Catholic Charities USA here; its wording is not ours to use, so the app gives these verses from the public-domain Douay-Rheims Bible.

### cpl-0688 · printed p. 440 (PDF p. 450) · Seasonal and Liturgical Prayers › Prayer for Advent

- **Printed title:** Collect for the First Sunday of Advent (Roman Missal)
- **Printed text was:** ICEL, The Roman Missal © 2010
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Roman Missal (2002), First Sunday of Advent, collect “Da, quaesumus, omnipotens Deus, hanc tuis fidelibus voluntatem”.
- **Credit line in the app:** Our translation from the Latin (Roman Missal)

```text
Grant, we beseech You, almighty God, to Your faithful this resolve: that, hastening with righteous deeds to meet Your Christ at His coming, they may be gathered at His right hand and be counted worthy to possess the heavenly kingdom. Through our Lord Jesus Christ, Your Son, who lives and reigns with You in the unity of the Holy Spirit, God, world without end. Amen.
```

### cpl-0691 · printed p. 442 (PDF p. 452) · Seasonal and Liturgical Prayers › Prayer for Christmas

- **Printed title:** Collect for the Nativity of the Lord (Mass at Night)
- **Printed text was:** ICEL, The Roman Missal © 2010
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Roman Missal (2002), Nativity of the Lord, Mass during the Night, collect “Deus, qui hanc sacratissimam noctem”.
- **Credit line in the app:** Our translation from the Latin (Roman Missal)

```text
O God, who made this most holy night shine with the brightness of the true Light, grant, we beseech You, that we who have known the mysteries of His light on earth may also delight in His joys in heaven. Who lives and reigns with You in the unity of the Holy Spirit, God, world without end. Amen.
```

### cpl-0692 · printed p. 442 (PDF p. 452) · Seasonal and Liturgical Prayers › Prayer for Christmas

- **Printed title:** Prayer of St. Leo the Great on the Nativity
- **Printed text was:** ICEL, The Liturgy of the Hours © 1973–75 (Office of Readings, Christmas)
- **Replacement:** Fresh translation from the original (ours, may be used in the book). St Leo the Great, Sermon 21 (1 on the Nativity), 3: “Agnosce, o christiane, dignitatem tuam”.
- **Credit line in the app:** Our translation from the Latin (St Leo the Great)

```text
Recognise, O Christian, your dignity, and, having been made a sharer in the divine nature, do not return by unworthy conduct to your former baseness. Remember of what Head and of what Body you are a member. Recall that you have been rescued from the power of darkness and brought over into the light and kingdom of God.
```

### cpl-0693 · printed p. 443 (PDF p. 453) · Seasonal and Liturgical Prayers › Prayer for Christmas

- **Printed title:** Short Christmas Prayer
- **Printed text was:** ICEL, The Roman Missal © 2010 (Gloria, first line)
- **Replacement:** Traditional public-domain wording. Luke 2:14, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
Glory to God in the highest; and on earth peace to men of good will. Amen.
```

### cpl-0697 · printed p. 444 (PDF p. 454) · Seasonal and Liturgical Prayers › Prayer for Lent

- **Printed title:** Collect for Ash Wednesday (Roman Missal)
- **Printed text was:** ICEL, The Roman Missal © 2010
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Roman Missal (2002), Ash Wednesday, collect “Concede nobis, Domine, praesidia militiae christianae sanctis inchoare ieiuniis”.
- **Credit line in the app:** Our translation from the Latin (Roman Missal)

```text
Grant us, O Lord, to begin with holy fasting the service of our Christian warfare, so that, as we go out to fight against the spirits of wickedness, we may be armed with the help of self-restraint. Through our Lord Jesus Christ, Your Son, who lives and reigns with You in the unity of the Holy Spirit, God, world without end. Amen.
```

### cpl-0703 · printed p. 447 (PDF p. 457) · Seasonal and Liturgical Prayers › Prayer for Palm Sunday

- **Printed title:** Collect for Palm Sunday (Roman Missal)
- **Printed text was:** ICEL, The Roman Missal © 2010
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Roman Missal (2002), Palm Sunday of the Passion of the Lord, collect “Omnipotens sempiterne Deus, qui humano generi, ad imitandum humilitatis exemplum”.
- **Credit line in the app:** Our translation from the Latin (Roman Missal)

```text
Almighty and eternal God, who, to give the human race an example of humility to follow, caused our Saviour to take flesh and to undergo the Cross, mercifully grant that we may learn the lesson of His patience and be found worthy to share in His Resurrection. Through our Lord Jesus Christ, Your Son, who lives and reigns with You in the unity of the Holy Spirit, God, world without end. Amen.
```

### cpl-0706 · printed p. 448 (PDF p. 458) · Seasonal and Liturgical Prayers › Prayer for Holy Thursday

- **Printed title:** Collect for Holy Thursday (Evening Mass of the Lord’s Supper)
- **Printed text was:** ICEL, The Roman Missal © 2010
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Roman Missal (2002), Evening Mass of the Lord’s Supper, collect “Sacratissimam, Deus, frequentantibus Cenam”.
- **Credit line in the app:** Our translation from the Latin (Roman Missal)

```text
O God, as we keep the most sacred Supper in which Your only-begotten Son, when He was about to give Himself up to death, entrusted to the Church a sacrifice new for all ages and the banquet of His love, grant us, we beseech You, to draw from so great a mystery the fullness of charity and of life. Through Christ our Lord. Amen.
```

### cpl-0709 · printed p. 450 (PDF p. 460) · Seasonal and Liturgical Prayers › 1. Prayer for Good Friday

- **Printed title:** 1. Prayer for Good Friday
- **New title:** Prayer before Communion, for Good Friday
- **Printed text was:** ICEL, The Roman Missal © 2010 (Order of Mass)
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Roman Missal (2002), Order of Mass, prayer before Communion “Domine Iesu Christe, Fili Dei vivi, qui ex voluntate Patris”.
- **Credit line in the app:** Our translation from the Latin (Order of Mass)

```text
Lord Jesus Christ, Son of the living God, who by the will of the Father, with the cooperation of the Holy Spirit, gave life to the world by Your death: deliver me by this Your most holy Body and Blood from all my sins and from every evil; make me always cling to Your commandments, and never let me be separated from You. Amen.
```

**New note (“About this prayer”):** This prayer comes from the Order of Mass, where it is said quietly before Communion; it is especially suited to Good Friday, when the Church receives Communion without celebrating Mass. It places the whole redemptive work of the Cross before the soul and asks for liberation from sin and for faithfulness to Christ. The book titles it “Prayer for Good Friday”; the app names its true source.

### cpl-0712 · printed p. 451 (PDF p. 461) · Seasonal and Liturgical Prayers › 1. Prayer for Holy Saturday

- **Printed title:** 1. Prayer for Holy Saturday
- **New title:** Prayer for Holy Saturday
- **Printed text was:** ICEL, The Liturgy of the Hours © 1973–75 (likely)
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Liturgia Horarum, Holy Saturday, collect “Omnipotens sempiterne Deus, cuius Unigenitus ad inferiora terrae descendit”.
- **Credit line in the app:** Our translation from the Latin (Liturgy of the Hours)

```text
Almighty and eternal God, whose only-begotten Son went down to the lower parts of the earth and rose from there in glory, mercifully grant that Your faithful, buried with Him through baptism, may by His Resurrection go forward to eternal life. Who lives and reigns with You in the unity of the Holy Spirit, God, world without end. Amen.
```

### cpl-0715 · printed p. 452 (PDF p. 462) · Seasonal and Liturgical Prayers › Prayer for Easter

- **Printed title:** Collect for Easter Sunday (Roman Missal)
- **Printed text was:** ICEL, The Roman Missal © 2010
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Roman Missal (2002), Easter Sunday, Mass during the Day, collect “Deus, qui hodierna die, per Unigenitum tuum, aeternitatis nobis aditum”.
- **Credit line in the app:** Our translation from the Latin (Roman Missal)

```text
O God, who on this day, through Your only-begotten Son, conquered death and opened to us the way into eternity, grant us, we beseech You, that we who celebrate the solemnity of the Lord’s Resurrection may, renewed by Your Spirit, rise up in the light of life. Through Christ our Lord. Amen.
```

### cpl-0718 · printed p. 453 (PDF p. 463) · Seasonal and Liturgical Prayers › Prayer for Pentecost

- **Printed title:** Collect for Pentecost Sunday (Roman Missal)
- **Printed text was:** ICEL, The Roman Missal © 2010
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Roman Missal (2002), Pentecost Sunday, Mass during the Day, collect “Deus, qui sacramento festivitatis hodiernae”.
- **Credit line in the app:** Our translation from the Latin (Roman Missal)

```text
O God, who by the mystery of today’s feast sanctify Your whole Church in every people and nation, pour out the gifts of the Holy Spirit over all the breadth of the world, and what Your divine goodness accomplished when the preaching of the Gospel first began, pour forth now also through the hearts of believers. Through Christ our Lord. Amen.
```

### cpl-0721 · printed p. 455 (PDF p. 465) · Seasonal and Liturgical Prayers › Prayer for Ordinary Time

- **Printed title:** Collect for Ordinary Time (sample from the Roman Missal)
- **Printed text was:** ICEL, The Roman Missal © 2010 (adapted)
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Roman Missal (2002), Sixth Sunday in Ordinary Time, collect “Deus, qui te in rectis et sinceris manere pectoribus asseris”.
- **Credit line in the app:** Our translation from the Latin (Roman Missal)

```text
O God, who declare that You dwell in upright and sincere hearts, grant that by Your grace we may become such that You will deign to make Your dwelling in us. Through Christ our Lord. Amen.
```

**New note (“About this prayer”):** The Collect of the Sixth Sunday in Ordinary Time in the Roman Missal, given here as a sample of the Sunday prayers of Ordinary Time. It asks that by grace the faithful may become a dwelling worthy of God, who makes His home in upright and sincere hearts.

### cpl-0724 · printed p. 456 (PDF p. 466) · Seasonal and Liturgical Prayers › Prayer for All Saints’ Day

- **Printed title:** Collect for All Saints (Roman Missal)
- **Printed text was:** ICEL, The Roman Missal © 2010
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Roman Missal (2002), All Saints, collect “Omnipotens sempiterne Deus, qui nos omnium Sanctorum tuorum merita sub una tribuisti celebritate venerari”.
- **Credit line in the app:** Our translation from the Latin (Roman Missal)

```text
Almighty and eternal God, who have granted us to honour in one solemn feast the merits of all Your Saints, grant us, we beseech You, through so many intercessors, the abundance of Your mercy for which we long. Through Christ our Lord. Amen.
```

### cpl-0728 · printed p. 457 (PDF p. 467) · Seasonal and Liturgical Prayers › Prayer for All Souls’ Day

- **Printed title:** Collect for All Souls (Roman Missal)
- **Printed text was:** ICEL, The Roman Missal © 2010
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Roman Missal (2002), Commemoration of All the Faithful Departed, first Mass, collect “Preces nostras, quaesumus, Domine, benignus exaudi”.
- **Credit line in the app:** Our translation from the Latin (Roman Missal)

```text
Graciously hear our prayers, O Lord, we beseech You, that, as our faith in Your Son, raised from the dead, is deepened, our hope too may be made firm in the awaited resurrection of Your servants. Through Christ our Lord. Amen.
```


## Other publishers and modern authors (Marian Fathers, ICS, Vatican/LEV, Catholic Charities USA, bishops’ conference, Thomas Merton, Prisons Week, Sisters of Life, Missionaries of Charity, EWTN, Fr Puhl’s Spiritual Exercises) (31)

### cpl-0002 · printed p. 7 (PDF p. 17) · Essential prayers › The Sign of the Cross

- **Printed title:** The Trisagion (Byzantine/Eastern Catholic form)
- **Printed text was:** Marians of the Immaculate Conception, Diary of St Faustina (English) © 1987, no. 476 (closing invocation)
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Byzantine liturgy, Trisagion “Ἅγιος ὁ Θεός, Ἅγιος Ἰσχυρός, Ἅγιος Ἀθάνατος, ἐλέησον ἡμᾶς” (5th century).
- **Credit line in the app:** Our translation from the Greek (Trisagion)

```text
Holy God, Holy Mighty, Holy Immortal, have mercy on us.
```

**New note (“About this prayer”):** The Thrice-Holy hymn of the Eastern liturgies, sung before the readings, used in the Roman rite on Good Friday and as the closing prayer of the Chaplet of Divine Mercy. The book’s wording of the second and third invocations follows the Marian Fathers’ copyrighted English translation of St Faustina’s Diary, so the app gives its own translation of the Greek.

### cpl-0036 · printed p. 38 (PDF p. 48) · Strength, Courage and Endurance › 5. Prayer During Suffering

- **Printed title:** The Suscipe (St. Ignatius of Loyola)
- **Printed text was:** Louis J. Puhl, SJ, The Spiritual Exercises of St. Ignatius (1951), still in copyright in the UK
- **Replacement:** Fresh translation from the original (ours, may be used in the book). St Ignatius of Loyola (1491–1556), Spiritual Exercises 234, “Tomad, Señor, y recibid”.
- **Credit line in the app:** Our translation from the Spanish (St Ignatius of Loyola)

```text
Take, Lord, and receive all my liberty, my memory, my understanding and all my will, all that I have and possess. You gave it to me; to you, Lord, I return it. All is yours: dispose of it entirely according to your will. Give me your love and your grace, for that is enough for me.
```

**New note (“About this prayer”):** The Suscipe closes the Contemplation to Attain Love in the Spiritual Exercises: everything we have is God’s gift, so we give it all back and ask only for His love and grace. The book’s wording follows Fr Puhl’s 1951 translation, which is still in copyright, so the app gives its own translation of St Ignatius’ Spanish.

### cpl-0089 · printed p. 102 (PDF p. 112) · MENTAL AND EMOTIONAL WELLBEING PRAYERS › Prayer for Panic

- **Printed title:** Litany of Trust (Selected Invocations) — Sr. Faustina Maria Pia, SV
- **New title:** Prayer of Trust (Psalms 55 and 30)
- **Printed text was:** Sr Faustina Maria Pia, SV, Litany of Trust © Sisters of Life
- **Replacement:** Traditional public-domain wording. Psalms 55:4–5 and 30:2 (Douay numbering), Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
From the height of the day I shall fear: but I will trust in thee. In God I will praise my words, in God I have put my trust: I will not fear what flesh can do against me. In thee, O Lord, have I hoped, let me never be confounded: deliver me in thy justice.
```

**New note (“About this prayer”):** Two psalms of trust: when fear comes, the psalmist trusts in God and will not fear what flesh can do. The book prints extracts from the Litany of Trust, which is copyrighted by the Sisters of Life, so the app gives these psalm verses instead.

### cpl-0093 · printed p. 106 (PDF p. 116) · MENTAL AND EMOTIONAL WELLBEING PRAYERS › Prayer for Stress

- **Printed title:** Suscipe ("Take, Lord, Receive") — St. Ignatius of Loyola
- **Printed text was:** Modernised form of Louis J. Puhl, SJ, The Spiritual Exercises of St. Ignatius (1951), still in copyright in the UK
- **Replacement:** Fresh translation from the original (ours, may be used in the book). St Ignatius of Loyola (1491–1556), Spiritual Exercises 234, “Tomad, Señor, y recibid”.
- **Credit line in the app:** Our translation from the Spanish (St Ignatius of Loyola)

```text
Take, Lord, and receive all my liberty, my memory, my understanding and all my will, all that I have and possess. You gave it to me; to you, Lord, I return it. All is yours: dispose of it entirely according to your will. Give me your love and your grace, for that is enough for me. Amen.
```

**New note (“About this prayer”):** The Suscipe (printed a second time in the book): everything we have is God’s gift, so we give it all back and ask only for His love and grace. The book’s wording follows Fr Puhl’s 1951 translation, which is still in copyright, so the app gives its own translation of St Ignatius’ Spanish, as for cpl-0036.

### cpl-0097 · printed p. 110 (PDF p. 120) · MENTAL AND EMOTIONAL WELLBEING PRAYERS › Prayer for Peace of Mind

- **Printed title:** Peace Prayer — St. Teresa of Calcutta
- **New title:** Silence and Peace (Isaiah 30 and Philippians 4)
- **Printed text was:** St Teresa of Calcutta, “The fruit of silence is prayer…” © Missionaries of Charity
- **Replacement:** Traditional public-domain wording. Isaiah 30:15 and Philippians 4:6–7, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
If you return and be quiet, you shall be saved: in silence and in hope shall your strength be. Be nothing solicitous; but in every thing, by prayer and supplication, with thanksgiving, let your petitions be made known to God. And the peace of God, which surpasseth all understanding, keep your hearts and minds in Christ Jesus.
```

**New note (“About this prayer”):** In silence and hope is our strength, and the peace of God keeps the hearts of those who pray. The book prints words of St Teresa of Calcutta, which are copyrighted by the Missionaries of Charity, so the app gives these Scripture verses instead.

### cpl-0136 · printed p. 141 (PDF p. 151) · MENTAL AND EMOTIONAL WELLBEING PRAYERS › Prayer During Burnout

- **Printed title:** Prayer During Burnout
- **New title:** Prayer in Burnout (Matthew 11 and Isaiah 40)
- **Printed text was:** Mother Angelica, prayer in times of discouragement © EWTN
- **Replacement:** Traditional public-domain wording. Matthew 11:28–30 and Isaiah 40:29, 31, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
Come to me, all you that labour, and are burdened, and I will refresh you. Take up my yoke upon you, and learn of me, because I am meek, and humble of heart: and you shall find rest to your souls. For my yoke is sweet and my burden light. It is he that giveth strength to the weary, and increaseth force and might to them that are not. But they that hope in the Lord shall renew their strength, they shall take wings as eagles, they shall run and not be weary, they shall walk and not faint.
```

**New note (“About this prayer”):** Christ calls all who labour and are burdened to come to Him for rest, and Isaiah promises that those who hope in the Lord will renew their strength. The book prints a prayer by Mother Angelica, which is copyrighted, so the app gives these Scripture passages instead.

### cpl-0191 · printed p. 169 (PDF p. 179) · GUIDANCE AND WISDOM PRAYERS › Prayer for Discernment

- **Printed title:** Prayer of Thomas Merton for Discernment
- **New title:** Prayer for Discernment from the Psalms
- **Printed text was:** Thomas Merton, Thoughts in Solitude © 1958 Abbey of Our Lady of Gethsemani (copyrighted English original; found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Psalms 24:4–5, 142:8, 142:10 and 22:4, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
Shew, O Lord, thy ways to me, and teach me thy paths. Direct me in thy truth, and teach me; for thou art God my Saviour; and on thee have I waited all the day long. Make the way known to me, wherein I should walk: for I have lifted up my soul to thee. Teach me to do thy will, for thou art my God. Thy good spirit shall lead me into the right land. For though I should walk in the midst of the shadow of death, I will fear no evils, for thou art with me. Amen.
```

**New note (“About this prayer”):** The book prints a well-known prayer by Thomas Merton here; it is still under copyright and has no older original to translate. The app gives instead the Psalms’ own prayer for guidance on an uncertain road, in the public-domain Douay-Rheims version: “Shew, O Lord, thy ways to me”, and the trust that God is with us even in the shadow of death.

### cpl-0258 · printed p. 202 (PDF p. 212) · FORGIVENESS AND MERCY PRAYERS › Prayer to Forgive Yourself

- **Printed title:** Traditional Divine Mercy Aspiration
- **Printed text was:** Marians of the Immaculate Conception, Diary of St Faustina (English) © 1987, no. 476
- **Replacement:** Fresh translation from the original (ours, may be used in the book). St Faustina Kowalska, “Jezu, ufam Tobie” and Diary 476 (Polish original).
- **Credit line in the app:** Our translation from the Polish (St Faustina)

```text
Jesus, I trust in You. Through His sorrowful
Passion, have mercy on us and on the whole world.
Amen.
```

### cpl-0259 · printed p. 203 (PDF p. 213) · FORGIVENESS AND MERCY PRAYERS › Prayer for Mercy

- **Printed title:** Prayer for Divine Mercy
- **Printed text was:** Marians of the Immaculate Conception, Diary of St Faustina (English) © 1987, no. 476
- **Replacement:** Fresh translation from the original (ours, may be used in the book). St Faustina Kowalska (d. 1938), Diary 476, Polish original: “Ojcze Przedwieczny, ofiaruję Ci Ciało i Krew, Duszę i Bóstwo…” and “Dla Jego bolesnej męki miej miłosierdzie dla nas i całego świata”.
- **Credit line in the app:** Our translation from the Polish (St Faustina)

```text
Eternal Father, I offer You the Body and Blood, the Soul and Divinity of Your most beloved Son, our Lord Jesus Christ, in propitiation for our sins and those of the whole world. Through His sorrowful Passion, have mercy on us and on the whole world. Amen.
```

### cpl-0361 · printed p. 249 (PDF p. 259) · GRATITUDE AND THANKSGIVING PRAYERS › Prayer for God’s Mercy

- **Printed title:** The Trisagion
- **Printed text was:** Marians of the Immaculate Conception, Diary of St Faustina (English) © 1987, no. 476 (closing invocation)
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Byzantine liturgy, Trisagion “Ἅγιος ὁ Θεός, Ἅγιος Ἰσχυρός, Ἅγιος Ἀθάνατος, ἐλέησον ἡμᾶς” (5th century).
- **Credit line in the app:** Our translation from the Greek (Trisagion)

```text
Holy God,
Holy Mighty,
Holy Immortal, have mercy on us. Amen.
```

**New note (“About this prayer”):** The Thrice-Holy hymn of the Eastern liturgies, used in the Roman rite on Good Friday. The book’s wording of the second and third invocations follows the Marian Fathers’ copyrighted English translation of St Faustina’s Diary, so the app gives its own translation of the Greek.

### cpl-0362 · printed p. 249 (PDF p. 259) · GRATITUDE AND THANKSGIVING PRAYERS › Prayer for God’s Mercy

- **Printed title:** Prayer for the Mercy of God
- **Printed text was:** Marians of the Immaculate Conception, Diary of St Faustina (English) © 1987, no. 950
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Roman Missal (1962), orationes diversae, “Deus, cui proprium est misereri semper et parcere”.
- **Credit line in the app:** Our translation from the Latin (Roman Missal)

```text
O God, whose property it is always to have mercy and to spare, receive our petition, that we and all Your servants who are bound by the chain of sins may, by the compassion of Your goodness, be mercifully set free. Through Christ our Lord. Amen.
```

**New note (“About this prayer”):** One of the best-known traditional prayers of the Roman Missal, also used in the Litany of the Saints: God’s nature is always to have mercy and to forgive. The book prints a prayer from the English edition of St Faustina’s Diary here; that translation is copyrighted, so the app gives this traditional prayer in its own translation from the Latin.

### cpl-0363 · printed p. 250 (PDF p. 260) · GRATITUDE AND THANKSGIVING PRAYERS › Prayer for God’s Mercy

- **Printed title:** Traditional Aspiration for Mercy
- **Printed text was:** Marians of the Immaculate Conception, Diary of St Faustina (English) © 1987, no. 476 (second sentence; found during this pass)
- **Replacement:** Fresh translation from the original (ours, may be used in the book). First sentence: the book’s own wording; second: St Faustina, Diary 476, Polish original “Dla Jego bolesnej męki miej miłosierdzie dla nas i całego świata”.
- **Credit line in the app:** The book’s own words and our translation from the Polish (St Faustina)

```text
Jesus, Son of the living God, have mercy on me. Through His sorrowful Passion, have mercy on us and on the whole world. Amen.
```

### cpl-0365 · printed p. 251 (PDF p. 261) · GRATITUDE AND THANKSGIVING PRAYERS › Prayer for Creation

- **Printed title:** Canticle-Inspired Prayer for Creation
- **Printed text was:** Short quotation of the Vatican (Laudato si’) English translation
- **Replacement:** Fresh translation from the original (ours, may be used in the book). First line: William H. Draper, “All creatures of our God and King” (published 1919; Draper d. 1933), public domain; second sentence: our translation of the Cantico delle creature.
- **Credit line in the app:** William H. Draper’s hymn (public domain) and our translation from the Umbrian

```text
All creatures of our God and King, lift up your voice and with us sing: Alleluia! Praised be You, my Lord, for our sister Mother Earth, who sustains and governs us. Amen.
```

### cpl-0366 · printed p. 251 (PDF p. 261) · GRATITUDE AND THANKSGIVING PRAYERS › Prayer for Creation

- **Printed title:** Traditional Praise of Creation (from the Canticle of the Creatures)
- **Printed text was:** Likely the Vatican (Laudato si’) English translation
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Cantico delle creature (Umbrian original).
- **Credit line in the app:** Our translation from the Umbrian (St Francis of Assisi)

```text
Praised be You, my Lord, with all Your creatures. Praised be You, my Lord, for our sister Mother Earth. Amen.
```

### cpl-0376 · printed p. 256 (PDF p. 266) · HOPE AND JOY PRAYERS › Prayer During Darkness

- **Printed title:** Counsel of St. John of the Cross in Darkness
- **Printed text was:** Kavanaugh and Rodriguez, The Collected Works of St John of the Cross (ICS Publications ©), Letter 19
- **Replacement:** Fresh translation from the original (ours, may be used in the book). St John of the Cross, Letter 19 to Doña Juana de Pedraza (Segovia, 12 October 1589), Spanish original: “Viva en fe y esperanza, aunque sea a oscuras, que en esas tinieblas ampara Dios al alma…”.
- **Credit line in the app:** Our translation from the Spanish (St John of the Cross)

```text
Live in faith and hope, even though it be in darkness, for in that darkness God shelters the soul. Cast your care upon God, for He holds you and will not forget you. Do not think that He is leaving you alone, for that would be to wrong Him.
```

### cpl-0473 · printed p. 309 (PDF p. 319) · WORK AND FINANCES PRAYERS › Prayer for Generosity

- **Printed title:** Prayer of St. Ignatius (Suscipe)
- **Printed text was:** Modernised form of Louis J. Puhl, SJ, The Spiritual Exercises of St. Ignatius (1951), still in copyright in the UK
- **Replacement:** Fresh translation from the original (ours, may be used in the book). St Ignatius of Loyola (1491–1556), Spiritual Exercises 234, “Tomad, Señor, y recibid”.
- **Credit line in the app:** Our translation from the Spanish (St Ignatius of Loyola)

```text
Take, Lord, and receive all my liberty, my memory, my understanding and all my will, all that I have and possess. You gave it to me; to you, Lord, I return it. All is yours: dispose of it entirely according to your will. Give me your love and your grace, for that is enough for me. Amen.
```

**New note (“About this prayer”):** The Suscipe (printed a third time in the book): everything we have is God’s gift, so we give it all back and ask only for His love and grace. The book’s wording follows Fr Puhl’s 1951 translation, which is still in copyright, so the app gives its own translation of St Ignatius’ Spanish, as for cpl-0036.

### cpl-0509 · printed p. 329 (PDF p. 339) · FAITH AND SPIRITUAL GROWTH PRAYERS › Prayer for Holiness

- **Printed title:** Prayer of St. Faustina for Mercy and Holiness
- **Printed text was:** Marians of the Immaculate Conception, Divine Mercy in My Soul (English translation of the Diary), copyright
- **Replacement:** Fresh translation from the original (ours, may be used in the book). St Faustina Kowalska (1905–1938), Diary 163, “Dopomóż mi do tego, o Panie, aby oczy moje były miłosierne”.
- **Credit line in the app:** Our translation from the Polish (St Faustina Kowalska)

```text
Help me, O Lord, that my eyes may be merciful, so that I may never suspect or judge by outward appearances, but see what is beautiful in my neighbours’ souls and come to their help. … Help me, Lord, that my hands may be merciful and full of good deeds, so that I may know only how to do good to my neighbour, and take upon myself the heavier and more toilsome tasks.
```

**New note (“About this prayer”):** Part of St Faustina’s prayer to be transformed into mercy: merciful eyes that do not judge by appearances and merciful hands that take on the heavier work. The book’s wording follows the Marian Fathers’ copyrighted English translation of the Diary, so the app gives its own translation of her Polish.

### cpl-0637 · printed p. 406 (PDF p. 416) · SOCIETY AND THE WORLD PRAYERS › Prayer for Peace

- **Printed title:** Pope Francis’ Prayer for Peace
- **New title:** Ancient Prayer for Peace
- **Printed text was:** Pope Francis, Invocation for Peace, Vatican Gardens, 8 June 2014 (© Libreria Editrice Vaticana; found while translating the remaining chapters)
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Gregorian Sacramentary, prayer for peace “Deus, auctor pacis et amator, quem nosse vivere, cui servire regnare est” (the source of the Collect for Peace in the Book of Common Prayer).
- **Credit line in the app:** Our translation from the Latin

```text
O God, author and lover of peace, whom to know is to live, whom to serve is to reign: protect Your suppliants from every assault, that we who trust in Your defence may fear the arms of no enemy. Through Christ our Lord. Amen.
```

**New note (“About this prayer”):** One of the oldest prayers for peace in the Roman tradition, from the Gregorian Sacramentary: to know God is to live, and to serve Him is to reign. The book prints Pope Francis’ Invocation for Peace of 2014 here; its English text is copyrighted by the Vatican publisher, so the app gives this ancient prayer in its own translation from the Latin.

### cpl-0638 · printed p. 407 (PDF p. 417) · SOCIETY AND THE WORLD PRAYERS › Prayer for Peace

- **Printed title:** Prayer for Peace by Pope Pius XII
- **New title:** Prayer for the Poor and for Peace
- **Printed text was:** Pope Pius XII, prayer for social justice and peace (© Libreria Editrice Vaticana; English translation source not recorded; found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Psalm 40:2 and Isaiah 58:7, Douay-Rheims (Challoner), public domain; the closing petition is in the book’s own words.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Blessed is he that understandeth concerning the needy and the poor: the Lord will deliver him in the evil day. Deal thy bread to the hungry, and bring the needy and the harbourless into thy house: when thou shalt see one naked, cover him, and despise not thy own flesh. Lord, give us a hunger and thirst for justice and charity, and grant peace in our days, to our families, our country and all nations. Amen.
```

**New note (“About this prayer”):** Words of Scripture on care for the poor: the blessing on those who understand the needy (Psalm 40) and the true fast of sharing bread with the hungry and shelter with the homeless (Isaiah 58), followed by a short prayer for justice, charity and peace. The book prints a prayer of Pope Pius XII here; its English text is not cleared for use, so the app gives this Scripture prayer instead.

### cpl-0639 · printed p. 407 (PDF p. 417) · SOCIETY AND THE WORLD PRAYERS › Prayer for Peace

- **Printed title:** Prayer to Our Lady Queen of Peace (Pope Francis, 2023)
- **New title:** Prayer to Our Lady, Queen of Peace
- **Printed text was:** Pope Francis, prayer to Mary, Queen of Peace (2023) (© Libreria Editrice Vaticana; found while translating the remaining chapters)
- **Replacement:** Fresh translation from the original (ours, may be used in the book). “Sub tuum praesidium” (the oldest known prayer to Our Lady, 3rd–4th century), with the invocation “Regina pacis, ora pro nobis”, added to the Litany of Loreto by Pope Benedict XV in 1917.
- **Credit line in the app:** Our translation from the Latin

```text
We fly to your protection, O holy Mother of God; despise not our petitions in our necessities, but deliver us always from all dangers, O glorious and blessed Virgin. Queen of Peace, pray for us.
```

**New note (“About this prayer”):** The Sub tuum praesidium is the oldest prayer to Our Lady that survives, found on an early Egyptian papyrus. Benedict XV added “Queen of Peace, pray for us” to the Litany of Loreto during the First World War. The book prints Pope Francis’ prayer of 2023 here; its English text is copyrighted by the Vatican publisher, so the app gives this ancient prayer in its own translation.

### cpl-0644 · printed p. 411 (PDF p. 421) · SOCIETY AND THE WORLD PRAYERS › Prayer for the Poor

- **Printed title:** Prayer for the Option for the Poor
- **New title:** Prayer for the Option for the Poor (Psalms 9 and 33)
- **Printed text was:** Excerpt of material linked to the US bishops’ conference; the printed text also merged two prayers (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Psalm 9:19 and Psalm 33:7, Douay-Rheims (Challoner), public domain; the petition is in the book’s own words.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
For the poor man shall not be forgotten to the end: the patience of the poor shall not perish for ever. This poor man cried, and the Lord heard him: and saved him out of all his troubles. Lord, You hear the cry of the poor; teach us to put their needs first and to defend their dignity. Amen.
```

**New note (“About this prayer”):** The Psalms promise that the poor will not be forgotten and that the Lord hears their cry. The book prints a prayer here whose author or publisher could not be traced, so it is treated as copyrighted and the app gives this Scripture prayer instead.

### cpl-0646 · printed p. 412 (PDF p. 422) · SOCIETY AND THE WORLD PRAYERS › Prayer for Refugees

- **Printed title:** Prayer to Saint Joseph for Migrants and Refugees
- **New title:** Memorare to Saint Joseph, for Migrants and Refugees
- **Printed text was:** Pope Francis, Message for the World Day of Migrants and Refugees (© Libreria Editrice Vaticana)
- **Replacement:** Traditional public-domain wording. Memorare to St Joseph, traditional (19th century), public domain.
- **Credit line in the app:** Traditional prayer (public domain)

```text
Remember, O most pure spouse of Mary, and my dearly beloved guardian, Saint Joseph, that never was it known that anyone who invoked thy care and requested thy help was left without consolation. Inspired with this confidence, I come to thee and fervently commend myself to thee. Despise not my petition, O foster father of the Redeemer, but graciously receive it. Amen.
```

**New note (“About this prayer”):** St Joseph led the Holy Family into exile in Egypt to save the Child from Herod (Matthew 2:13–15), so the Church entrusts migrants and refugees to his care. This traditional Memorare to St Joseph can be prayed for all who are forced to leave their homes. The book prints a prayer by Pope Francis here; its text belongs to the Vatican publisher, so the app gives this public-domain prayer instead.

### cpl-0647 · printed p. 412 (PDF p. 422) · SOCIETY AND THE WORLD PRAYERS › Prayer for Refugees

- **Printed title:** Opening Prayer for Refugees and Immigrants
- **New title:** Prayer for Refugees and Immigrants (Leviticus 19)
- **Printed text was:** Prayer for refugees and immigrants close to bishops’-conference and Missal wording (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Leviticus 19:34 and Psalm 145:9, Douay-Rheims (Challoner), public domain; the petition is in the book’s own words.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
But let him be among you as one of the same country: and you shall love him as yourselves: for you were strangers in the land of Egypt. The Lord keepeth the strangers. Lord, look with compassion on refugees, exiles and immigrants; grant them a home, and give us kind hearts to welcome them. Amen.
```

**New note (“About this prayer”):** God commanded Israel to love the stranger as themselves, remembering that they too were strangers in Egypt. The book prints a prayer here whose author or publisher could not be traced, so it is treated as copyrighted and the app gives this Scripture prayer instead.

### cpl-0655 · printed p. 417 (PDF p. 427) · SOCIETY AND THE WORLD PRAYERS › Prayer for Prisoners

- **Printed title:** Prisons Week Prayer
- **New title:** Prayer for Prisoners and Their Families
- **Printed text was:** Prisons Week (UK) prayer (© Prisons Week; permission not recorded; found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Hebrews 13:3, Psalm 145:7, Psalm 101:21 and Micah 6:8, Douay-Rheims (Challoner), public domain; the petition is in the book’s own words.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Remember them that are in bands, as if you were bound with them. The Lord looseth them that are fettered. Lord, hear the groans of them that are in fetters; comfort prisoners and their families, heal the victims of crime, and teach us all to do judgment and to love mercy. Amen.
```

**New note (“About this prayer”):** Scripture asks us to remember prisoners as if we were bound with them (Hebrews 13), and the Psalms praise the Lord who sets captives free. The book prints the Prisons Week prayer here; that charity’s wording is under copyright and no permission is recorded, so the app gives this Scripture prayer instead.

### cpl-0664 · printed p. 421 (PDF p. 431) · SOCIETY AND THE WORLD PRAYERS › Prayer for Doctors

- **Printed title:** Prayer of St. John Paul II for Healthcare
- **New title:** Prayer for Physicians (Sirach 38)
- **Printed text was:** St John Paul II, prayer for healthcare professionals (© Libreria Editrice Vaticana); the text also began with a stray heading line (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Sirach 38:1, 4 and 14, Douay-Rheims (Challoner), public domain; the petition is in the book’s own words.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Honour the physician for the need thou hast of him: for the most High hath created him. The most High hath created medicines out of the earth, and a wise man will not abhor them. Lord, bless all who care for the sick: hear them when they beseech You to prosper what they give for ease and remedy, and give them wisdom, skill and compassion. Amen.
```

**New note (“About this prayer”):** Sirach 38 is Scripture’s great passage on doctors and medicine: God created the physician and the remedies of the earth, and doctors too pray that their care may bring healing. The book prints a prayer of St John Paul II here; its English text is copyrighted by the Vatican publisher, so the app gives this Scripture prayer instead.

### cpl-0668 · printed p. 426 (PDF p. 436) · SOCIETY AND THE WORLD PRAYERS › Prayer for Nurses

- **Printed title:** Prayer of St. John Paul II for Healthcare Professionals
- **New title:** Prayer to St Luke, Patron of Physicians (Roman Missal)
- **Printed text was:** St John Paul II, prayer for healthcare professionals (© Libreria Editrice Vaticana; found while translating the remaining chapters)
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Roman Missal (1962), St Luke, 18 October, collect “Interveniat pro nobis, quaesumus, Domine, sanctus tuus Lucas Evangelista”.
- **Credit line in the app:** Our translation from the Latin (Roman Missal)

```text
May Your holy Evangelist Luke intercede for us, we beseech You, O Lord, who for the honour of Your name continually bore in his body the mortification of the Cross. Through Christ our Lord. Amen.
```

**New note (“About this prayer”):** St Luke, “the most dear physician” (Colossians 4:14), is the patron of doctors and all who care for the sick. This is the traditional Collect of his feast. The book prints a prayer of St John Paul II here; its English text is copyrighted by the Vatican publisher, so the app gives this collect in its own translation from the Latin.

### cpl-0671 · printed p. 428 (PDF p. 438) · SOCIETY AND THE WORLD PRAYERS › Prayer for Scientists

- **Printed title:** Prayer of St. John Paul II at the Tomb of St. Albert the Great
- **New title:** Prayer for Scientists and Scholars
- **Printed text was:** St John Paul II, prayer at the tomb of St Albert the Great (© Libreria Editrice Vaticana; found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Psalm 103:24 and Wisdom 13:5, Douay-Rheims (Challoner), public domain; the petition is in the book’s own words.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
How great are thy works, O Lord? thou hast made all things in wisdom: the earth is filled with thy riches. For by the greatness of the beauty, and of the creature, the creator of them may be seen, so as to be known thereby. Lord, through the intercession of St Albert the Great, let all who study Your creation be led by it to know and love You, the Creator of all. Amen.
```

**New note (“About this prayer”):** St Albert the Great, patron of scientists, taught that the study of nature leads to God. The Psalms and the Book of Wisdom say the same: the beauty of creation shows its Creator. The book prints a prayer of St John Paul II here; its English text is copyrighted by the Vatican publisher, so the app gives this Scripture prayer instead.

### cpl-0676 · printed p. 431 (PDF p. 441) · SOCIETY AND THE WORLD PRAYERS › Prayer for the Environment

- **Printed title:** The Canticle of the Creatures (St. Francis of Assisi)
- **Printed text was:** Likely the Vatican (Laudato si’) or a Franciscan English translation
- **Replacement:** Fresh translation from the original (ours, may be used in the book). St Francis of Assisi, Cantico delle creature (c. 1224–1226), Umbrian original “Altissimu, onnipotente, bon Signore”.
- **Credit line in the app:** Our translation from the Umbrian (St Francis of Assisi)

```text
Most High, all-powerful, good Lord, Yours are the praises, the glory and the honour and every blessing. To You alone, Most High, do they belong… Praised be You, my Lord, with all Your creatures, especially my lord Brother Sun… Praised be You, my Lord, for Sister Moon and the stars… Praised be You, my Lord, for Brother Wind and for the air… Praised be You, my Lord, for Sister Water… Praised be You, my Lord, for Brother Fire… Praised be You, my Lord, for our sister Mother Earth, who sustains and governs us… Praised be You, my Lord, for those who forgive for love of You… Praised be You, my Lord, for our Sister Bodily Death… Praise and bless my Lord, and give Him thanks, and serve Him with great humility.
```

### cpl-0677 · printed p. 432 (PDF p. 442) · SOCIETY AND THE WORLD PRAYERS › Prayer for the Environment

- **Printed title:** Prayer for Creation (Catholic Bishops’ Conference)
- **New title:** Prayer for Creation (Psalm 104)
- **Printed text was:** A bishops’ conference prayer for creation (copyright holder not confirmed)
- **Replacement:** Traditional public-domain wording. Psalm 103:24, 30 (Hebrew numbering 104), Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
How great are thy works, O Lord! thou hast made all things in wisdom: the earth is filled with thy riches. Thou shalt send forth thy spirit, and they shall be created: and thou shalt renew the face of the earth. (Psalm 103(104):24, 30)
```

**New note (“About this prayer”):** Psalm 104 praises God for the wisdom and abundance of creation and for the Spirit who renews the face of the earth; the Church sings verse 30 at Pentecost. The book prints a contemporary prayer from a bishops’ conference here; its wording is not ours to use, so the app gives these public-domain verses instead.

### cpl-0678 · printed p. 432 (PDF p. 442) · SOCIETY AND THE WORLD PRAYERS › Prayer for the Environment

- **Printed title:** Prayer of Pope Leo XIV for Our Relationship with Creation
- **New title:** Canticle of Creation (Daniel 3)
- **Printed text was:** Pope Leo XIV, prayer intention for September 2025 (© Libreria Editrice Vaticana)
- **Replacement:** Traditional public-domain wording. Daniel 3:57, 59, 74, 76 (Canticle of the Three Young Men), Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
All ye works of the Lord, bless the Lord: praise and exalt him above all for ever. O ye heavens, bless the Lord: praise and exalt him above all for ever. O let the earth bless the Lord: let it praise and exalt him above all for ever. O all ye things that spring up in the earth, bless the Lord: praise and exalt him above all for ever. (Daniel 3:57, 59, 74, 76)
```

**New note (“About this prayer”):** Verses from the Canticle of the Three Young Men (Daniel 3), which the Church prays at Morning Prayer on Sundays and feasts. Every creature is called to bless its Creator. The book prints a 2025 prayer of Pope Leo XIV here; its text belongs to the Vatican publisher, so the app gives these public-domain verses instead.

### cpl-0679 · printed p. 433 (PDF p. 443) · SOCIETY AND THE WORLD PRAYERS › Prayer During War

- **Printed title:** Prayer for Peace (Pope Pius XII)
- **New title:** Prayer for Peace (Roman Missal)
- **Printed text was:** Pope Pius XII, prayer to the Immaculate Virgin for peace (© Libreria Editrice Vaticana; English translation source not recorded; found while translating the remaining chapters)
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Roman Missal (1962), Votive Mass for Peace, collect “Deus, a quo sancta desideria, recta consilia et iusta sunt opera”.
- **Credit line in the app:** Our translation from the Latin (Roman Missal)

```text
O God, from whom are holy desires, right counsels and just works: give to Your servants that peace which the world cannot give; that our hearts may be set on keeping Your commandments, and that, the fear of enemies being taken away, our times may by Your protection be peaceful. Through Christ our Lord. Amen.
```

**New note (“About this prayer”):** The Church’s ancient Collect for Peace, prayed at the Votive Mass for Peace and at Vespers: it asks for the peace that the world cannot give. The book prints a prayer of Pope Pius XII here; its English text is not cleared for use, so the app gives this collect in its own translation from the Latin.


## Modern copyrighted Bible translations (84)

### cpl-0101 · printed p. 114 (PDF p. 124) · MENTAL AND EMOTIONAL WELLBEING PRAYERS › Prayer for Emotional Healing

- **Printed title:** Prayer from Philippians 4:6–7
- **Printed text was:** RSV-2CE (© NCC/Ignatius), and the label did not match the wording quoted in the note
- **Replacement:** Traditional public-domain wording. Philippians 4:6–7, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
Be nothing solicitous; but in every thing, by prayer and supplication, with thanksgiving, let your petitions be made known to God. And the peace of God, which surpasseth all understanding, keep your hearts and minds in Christ Jesus. (Philippians 4:6–7, Douay-Rheims)
```

### cpl-0110 · printed p. 123 (PDF p. 133) · MENTAL AND EMOTIONAL WELLBEING PRAYERS › Prayer for Heartbreak

- **Printed title:** Prayer Based on Lamentations 3:22–23
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Lamentations 3:22–23, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
The mercies of the Lord that we are not consumed: because his commiserations have not failed.
They are new every morning, great is thy faithfulness. Lord, in this heartbreak, let me hope in You, for You alone renew my heart each day.
```

### cpl-0113 · printed p. 125 (PDF p. 135) · MENTAL AND EMOTIONAL WELLBEING PRAYERS › Prayer After Betrayal

- **Printed title:** Scripture – Matthew 5:44 & Luke 23:34
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Matthew 5:44 and Luke 23:34, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
But I say to you, Love your enemies… and pray for them that persecute and calumniate you… And Jesus said: Father, forgive them, for they know not what they do.
```

### cpl-0114 · printed p. 125 (PDF p. 135) · MENTAL AND EMOTIONAL WELLBEING PRAYERS › Prayer After Betrayal

- **Printed title:** Scripture – Psalm 55:12-14, 16, 22
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Psalm 54:13–15, 17, 23 (Hebrew numbering 55:12–14, 16, 22), Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
For if my enemy had reviled me, I would verily have borne with it. And if he that hated me had spoken great things against me, I would perhaps have hidden myself from him. But thou a man of one mind, my guide, and my familiar, who didst take sweetmeats together with me: in the house of God we walked with consent… But I have cried to God: and the Lord will save me… Cast thy care upon the Lord, and he shall sustain thee: he shall not suffer the just to waver for ever.
```

### cpl-0120 · printed p. 130 (PDF p. 140) · MENTAL AND EMOTIONAL WELLBEING PRAYERS › Prayer for Hope

- **Printed title:** Scripture – Romans 15:13
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Romans 15:13, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Now the God of hope fill you with all joy and peace in believing; that you may abound in hope, and in the power of the Holy Ghost.
```

### cpl-0223 · printed p. 185 (PDF p. 195) · GUIDANCE AND WISDOM PRAYERS › Prayer Before Travelling

- **Printed title:** Prayer Based on the Canticle of Zechariah
- **Printed text was:** Modern translation (uncertain; close to ICET/ELLC)
- **Replacement:** Traditional public-domain wording. Luke 1:78–79, Douay-Rheims (Challoner), public domain; last sentence is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
(Luke 1:78–79)
Through the bowels of the mercy of our God, in which the Orient from on high hath visited us, to enlighten them that sit in darkness and in the shadow of death, to direct our feet into the way of peace. Lord, guide our steps on this journey and bring us home in peace.
```

### cpl-0224 · printed p. 186 (PDF p. 196) · GUIDANCE AND WISDOM PRAYERS › Prayer Before Travelling

- **Printed title:** Prayer Based on Genesis 24:7
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Genesis 24:7, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
The Lord God of heaven… will send his angel before thee. Lord, go before us and clear our path.
```

### cpl-0225 · printed p. 186 (PDF p. 196) · GUIDANCE AND WISDOM PRAYERS › Prayer Before Travelling

- **Printed title:** Prayer Based on Tobit 5:17
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Tobias (Tobit) 5:21 (Vulgate numbering), Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
May you have a good journey, and God be with you in your way, and his angel accompany you. Lord, bless this journey as You blessed the road of Tobias.
```

### cpl-0226 · printed p. 187 (PDF p. 197) · GUIDANCE AND WISDOM PRAYERS › Prayer Before a Difficult Conversation

- **Printed title:** Prayer for Guidance in Difficult Speech
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Psalm 140:3 (Hebrew numbering 141:3), Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Set a watch, O Lord, before my mouth: and a door round about my lips. Help me to speak the truth in love, with clarity, humility, and charity. Give me the right words and the right silence. Amen.
```

### cpl-0231 · printed p. 189 (PDF p. 199) · GUIDANCE AND WISDOM PRAYERS › Prayer Before Public Speaking

- **Printed title:** Traditional Prayer Before Speaking
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Psalm 50:17 and 140:3 (Hebrew numbering 51:15 and 141:3), Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
O Lord, thou wilt open my lips: and my mouth shall declare thy praise. (Psalm 50:17) Set a watch, O Lord, before my mouth: and a door round about my lips. (Psalm 140:3) Amen.
```

### cpl-0239 · printed p. 192 (PDF p. 202) · GUIDANCE AND WISDOM PRAYERS › Prayer for Understanding

- **Printed title:** Prayer for Clarity of Mind
- **Printed text was:** RSV © NCC (Psalm 119:34, 18; the audit had listed it as short Scripture lines) (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Psalm 118:34 and 118:18 (Vulgate numbering), with “Lord,” added, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Lord, give me understanding, and I will search thy law; and I will keep it with my whole heart. Open thou my eyes: and I will consider the wondrous things of thy law. Amen.
```

### cpl-0241 · printed p. 194 (PDF p. 204) · FORGIVENESS AND MERCY PRAYERS › FORGIVENESS AND MERCY PRAYERS

- **Printed title:** Prayer for Repentance
- **New title:** The Miserere (Psalm 51)
- **Printed text was:** RSV © NCC (found during this pass); the text also began with a stray heading line
- **Replacement:** Traditional public-domain wording. Psalm 50:3–6, 12–14 (Hebrew numbering 51), Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
Have mercy on me, O God, according to thy great mercy. And according to the multitude of thy tender mercies blot out my iniquity. Wash me yet more from my iniquity, and cleanse me from my sin. For I know my iniquity, and my sin is always before me. To thee only have I sinned, and have done evil before thee… Create a clean heart in me, O God: and renew a right spirit within my bowels. Cast me not away from thy face; and take not thy holy spirit from me. Restore unto me the joy of thy salvation, and strengthen me with a perfect spirit.
```

**New note (“About this prayer”):** Psalm 51 (the Miserere), traditionally attributed to King David after his sin with Bathsheba, is the Church’s principal penitential psalm. It has been prayed for centuries in the Liturgy of the Hours, in preparation for Confession, and in times of personal repentance. Its plea for a clean heart and the restoration of joy remains the model of true contrition.

### cpl-0251 · printed p. 199 (PDF p. 209) · FORGIVENESS AND MERCY PRAYERS › Prayer for Forgiveness

- **Printed title:** Prayer of the Prodigal Son (Luke 15:18–19)
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Luke 15:18–19, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Father, I have sinned against heaven, and before thee:
I am not worthy to be called thy son: make me as one of thy hired servants. Lord, receive me back as You received the prodigal, and clothe me again in the robe of Your grace. Amen.
```

### cpl-0255 · printed p. 201 (PDF p. 211) · FORGIVENESS AND MERCY PRAYERS › Prayer to Forgive Others

- **Printed title:** Prayer Based on the Beatitudes
- **Printed text was:** RSV/NAB wording (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Matthew 5:7, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Lord Jesus Christ, You said, “Blessed are the merciful: for they shall obtain mercy.” Yet I am so quick to condemn and so slow to forgive. Have mercy on me and teach me to show mercy. Amen.
```

### cpl-0265 · printed p. 205 (PDF p. 215) · FORGIVENESS AND MERCY PRAYERS › Prayer for Purity of Heart

- **Printed title:** Prayer for a Clean Heart
- **Printed text was:** ESV © Crossway, Psalm 51:10–12 verbatim (found while translating the Forgiveness chapter)
- **Replacement:** Traditional public-domain wording. Psalm 50:12–14 (Hebrew numbering 51:10–12), Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
Create a clean heart in me, O God: and renew a right spirit within my bowels. Cast me not away from thy face; and take not thy holy spirit from me. Restore unto me the joy of thy salvation, and strengthen me with a perfect spirit. Amen.
```

### cpl-0272 · printed p. 209 (PDF p. 219) · FORGIVENESS AND MERCY PRAYERS › 1. Prayer Against Anger

- **Printed title:** Prayer for Meekness
- **Printed text was:** RSV © NCC / KJV (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Matthew 5:4 (Vulgate numbering; 5:5 in modern Bibles), Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Lord Jesus, You said, “Blessed are the meek: for they shall possess the land.” Deliver me from the spirit of anger and retaliation. Teach me to be slow to wrath and quick to forgive, that I may find rest for my soul in You. Amen.
```

### cpl-0278 · printed p. 211 (PDF p. 221) · FORGIVENESS AND MERCY PRAYERS › Prayer Against Greed

- **Printed title:** Prayer for Detachment
- **Printed text was:** ESV © Crossway (found during this pass)
- **Replacement:** Traditional public-domain wording. Luke 12:15, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Lord Jesus, You said, “Take heed and beware of all covetousness; for a man’s life doth not consist in the abundance of things which he possesseth.” Free me from the love of money and the desire to possess. Teach me to seek first the Kingdom of God. Amen.
```

### cpl-0282 · printed p. 213 (PDF p. 223) · FORGIVENESS AND MERCY PRAYERS › 1. Prayer Against Lust

- **Printed title:** Traditional Aspiration for Purity of Heart
- **Printed text was:** KJV/ESV wording (KJV is under Crown rights in the UK) (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Psalm 50:12 (Hebrew numbering 51:10), Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Create a clean heart in me, O God: and renew a right spirit within my bowels. (Psalm 50:12) Jesus, meek and humble of heart, make my heart like unto Thine. Amen.
```

### cpl-0311 · printed p. 226 (PDF p. 236) · PROTECTION PRAYERS › Prayer for Safe Travel

- **Printed title:** Prayer Based on Exodus 23:20
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Exodus 23:20, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Behold I will send my angel, who shall go before thee, and keep thee in thy journey, and bring thee into the place that I have prepared. Lord, send Your angel before us on this journey.
```

### cpl-0337 · printed p. 239 (PDF p. 249) · GRATITUDE AND THANKSGIVING PRAYERS › Prayer of Gratitude

- **Printed title:** Prayer of Grateful Praise
- **Printed text was:** RSV © NCC / KJV (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Psalm 102:1–2 (Hebrew numbering 103:1–2), Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Bless the Lord, O my soul: and let all that is within me bless
his holy name. Bless the Lord, O my soul, and never forget all he hath done for thee. Amen.
```

### cpl-0339 · printed p. 239 (PDF p. 249) · GRATITUDE AND THANKSGIVING PRAYERS › Prayer of Gratitude

- **Printed title:** Prayer Based on 1 Thessalonians 5:16–18
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. 1 Thessalonians 5:16–18, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Always rejoice. Pray without ceasing. In all things give thanks; for this is the will of God in Christ Jesus concerning you all.
```

### cpl-0371 · printed p. 254 (PDF p. 264) · HOPE AND JOY PRAYERS › Prayer for Hope

- **Printed title:** Prayer Based on Isaiah 40:31
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Isaiah 40:31, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
But they that hope in the Lord shall renew their strength, they shall take wings as eagles, they shall run and not be weary, they shall walk and not faint.
```

### cpl-0381 · printed p. 259 (PDF p. 269) · HOPE AND JOY PRAYERS › Prayer for New Beginnings

- **Printed title:** Traditional Prayer for New Beginnings
- **Printed text was:** KJV/ESV wording (KJV is under Crown rights in the UK) (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Psalm 50:12 (Hebrew numbering 51:10), Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Create a clean heart in me, O God: and renew a right spirit within my bowels. (Psalm 50:12) Amen.
```

### cpl-0383 · printed p. 260 (PDF p. 270) · HOPE AND JOY PRAYERS › Prayer During Waiting

- **Printed title:** Prayer While Waiting on God’s Timing
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Psalm 30:16 (Hebrew numbering 31:15), Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Lord, my lots are in thy hands. While I wait, purify my desires, strengthen my faith, and prepare me for whatever You will give or withhold. Help me to use this waiting time well. Amen.
```

### cpl-0384 · printed p. 260 (PDF p. 270) · HOPE AND JOY PRAYERS › Prayer During Waiting

- **Printed title:** Traditional Prayer of Patient Waiting
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Psalm 129:5–6 (Hebrew numbering 130:5–6), Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
My soul hath hoped in the Lord. From the morning watch even until night, let Israel hope in the Lord. (Psalm 129:5–6) Jesus, I trust in You. Amen.
```

### cpl-0395 · printed p. 265 (PDF p. 275) · HOPE AND JOY PRAYERS › Prayer for Renewal

- **Printed title:** Prayer for Interior Renewal
- **Printed text was:** ESV © Crossway, Psalm 51:10, 12 (found while translating the Forgiveness chapter)
- **Replacement:** Traditional public-domain wording. Psalm 50:12, 14 (Hebrew numbering 51:10, 12), Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
Create a clean heart in me, O God: and renew a right spirit within my bowels. Restore unto me the joy of thy salvation, and strengthen me with a perfect spirit. Amen.
```

### cpl-0399 · printed p. 267 (PDF p. 277) · HOPE AND JOY PRAYERS › Prayer for Inner Peace

- **Printed title:** Prayer for Peace Based on Psalm 4
- **Printed text was:** RSV/NRSV (adapted)
- **Replacement:** Traditional public-domain wording. Psalm 4:7, 9, Douay-Rheims (Challoner), public domain; last sentence is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
The light of thy countenance, O Lord, is signed upon us: thou hast given gladness in my heart. In peace in the selfsame I will sleep, and I will rest: for thou, O Lord, singularly hast settled me in hope. Grant me the peace that the world cannot give.
```

### cpl-0402 · printed p. 270 (PDF p. 280) · Family and Relationships › Prayer for Marriage

- **Printed title:** Prayer based on Matthew 19:6
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Matthew 19:6, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
What therefore God hath joined together, let no man put asunder.
Lord, preserve in perfect unity the bond You have established between husband and wife, and keep this marriage faithful until death. Amen.
```

### cpl-0404 · printed p. 271 (PDF p. 281) · Family and Relationships › Prayer for Husband

- **Printed title:** Prayer based on Ephesians 5:25
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Ephesians 5:25, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Husbands, love your wives, as Christ also loved the church, and delivered himself up for it. Lord, grant my husband the grace to love with this same self-sacrificing love. Amen.
```

### cpl-0407 · printed p. 273 (PDF p. 283) · Family and Relationships › Prayer for Wife

- **Printed title:** Prayer based on Proverbs 31:10–12
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Proverbs 31:10–12, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Who shall find a valiant woman?
Far and from the uttermost coasts is the price of her.
The heart of her husband trusteth in her…
She will render him good, and not evil, all the days of her life.
Lord, grant my wife the grace to be such a woman in Your sight. Amen.
```

### cpl-0411 · printed p. 275 (PDF p. 285) · Family and Relationships › Prayer for Children

- **Printed title:** Prayer based on Mark 10:14
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Mark 10:14, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Suffer the little children to come unto me, and forbid them not; for of such is the kingdom of God. Lord Jesus, bless my children and keep them close to Your Heart. Amen.
```

### cpl-0414 · printed p. 277 (PDF p. 287) · Family and Relationships › Prayer for Parents

- **Printed title:** Prayer based on Sirach 3:2–6
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Ecclesiasticus (Sirach) 3:4–5 (Vulgate numbering), Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
He that loveth God, shall obtain pardon for his sins by prayer… And he that honoureth his mother is as one that layeth up a treasure. Lord, grant me the grace to honour my parents, and bless them abundantly for my sake. Amen.
```

### cpl-0416 · printed p. 278 (PDF p. 288) · Family and Relationships › Prayer for Grandparents

- **Printed title:** Prayer based on Psalm 92:14
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Psalm 91:15 (Hebrew numbering 92:14), Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
They shall still increase in a fruitful old age: and shall be well treated. Lord, bless my grandparents; may their later years be fruitful in prayer, example, and love. Amen.
```

### cpl-0420 · printed p. 279 (PDF p. 289) · Family and Relationships › Prayer for Grandchildren

- **Printed title:** Prayer based on Psalm 103:17
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Psalm 102:17 (Hebrew numbering 103:17), Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
But the mercy of the Lord is from eternity and unto eternity upon them that fear him: and his justice unto children’s children. Lord, extend Your mercy to my grandchildren. Amen.
```

### cpl-0421 · printed p. 280 (PDF p. 290) · Family and Relationships › Prayer for Siblings

- **Printed title:** Prayer based on Psalm 133
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Psalm 132:1 (Hebrew numbering 133:1), Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Behold how good and how pleasant it is for brethren to dwell in unity.
Lord, grant that my brothers and sisters and I may live in the peace and charity that come from You. Amen.
```

### cpl-0426 · printed p. 282 (PDF p. 292) · Family and Relationships › Prayer for Adoption

- **Printed title:** Prayer based on Ephesians 1:5
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Ephesians 1:5, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Who hath predestinated us unto the adoption of children through Jesus
Christ unto himself: according to the purpose of his will.
Lord, You have made us Your children by adoption.
Bless every human adoption, that it may reflect the love by which You have adopted us in Christ. Amen.
```

### cpl-0429 · printed p. 284 (PDF p. 294) · Family and Relationships › Prayer During Pregnancy

- **Printed title:** Prayer based on Luke 1:42
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Luke 1:42, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Blessed art thou among women, and blessed is the fruit of thy womb.
Lord, bless the fruit of this womb and keep both mother and child under Your care. Amen.
```

### cpl-0431 · printed p. 285 (PDF p. 295) · Family and Relationships › Prayer for an Unborn Child

- **Printed title:** Prayer based on Psalm 139:13–16
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Psalm 138:13–14, 16 (Hebrew numbering 139:13–14, 16), Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
For thou hast possessed my reins: thou hast protected me from my mother’s womb.
I will praise thee, for thou art fearfully magnified: wonderful are thy works…
Thy eyes did see my imperfect being.
Lord, watch over this unborn child whom You are forming by Your hand. Amen.
```

### cpl-0435 · printed p. 287 (PDF p. 297) · Family and Relationships › Prayer for New Parents

- **Printed title:** Prayer based on Psalm 127:3
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Psalm 126:3 (Hebrew numbering 127:3), Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Behold the inheritance of the Lord are children: the reward, the fruit of the womb. Lord, we thank You for this gift. Help us to receive it with gratitude and to raise this child according to Your will. Amen.
```

### cpl-0437 · printed p. 288 (PDF p. 298) · Family and Relationships › Prayer for Family Unity

- **Printed title:** Prayer based on John 17:21
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. John 17:21, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
That they all may be one, as thou, Father, in me, and I in thee. Lord Jesus, grant unity to our family according to the unity that exists in the Holy Trinity. Amen.
```

### cpl-0438 · printed p. 289 (PDF p. 299) · Family and Relationships › Prayer for Family Unity

- **Printed title:** Prayer based on Psalm 133:1
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Psalm 132:1 (Hebrew numbering 133:1), Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Behold how good and how pleasant it is for brethren to dwell in unity.
Lord, grant that our family may live in the unity and peace that come from You. Amen.
```

### cpl-0440 · printed p. 290 (PDF p. 300) · Family and Relationships › Prayer After Divorce

- **Printed title:** Prayer based on Psalm 34:18
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Psalm 33:19 (Hebrew numbering 34:18), Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
The Lord is nigh unto them that are of a contrite heart: and he will save the humble of spirit. Lord, draw near to all who are crushed by the pain of divorce. Console and strengthen them by Your presence. Amen.
```

### cpl-0442 · printed p. 291 (PDF p. 301) · Family and Relationships › Prayer for Reconciliation

- **Printed title:** Prayer based on Matthew 5:23–24
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Matthew 5:23–24, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
If therefore thou offer thy gift at the altar, and there thou remember that thy brother hath any thing against thee; leave there thy offering before the altar, and go first to be reconciled to thy brother. Lord, give us the humility and courage to seek reconciliation with those from whom we are estranged. Amen.
```

### cpl-0444 · printed p. 292 (PDF p. 302) · Family and Relationships › Prayer for Reconciliation

- **Printed title:** Prayer based on 2 Corinthians 5:18–19
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. 2 Corinthians 5:18, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
God… hath reconciled us to himself by Christ; and hath given to us the ministry of reconciliation. Lord, make us instruments of Your reconciliation in our families and among those who are divided. Amen.
```

### cpl-0445 · printed p. 292 (PDF p. 302) · Family and Relationships › Prayer for Friendships

- **Printed title:** Prayer based on Sirach 6:14–16
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Ecclesiasticus (Sirach) 6:14–15, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
A faithful friend is a strong defence: and he that hath found him, hath found a treasure. Nothing can be compared to a faithful friend… Lord, bless my friendships. Grant that they may be true, loyal, and ordered to You. Amen.
```

### cpl-0446 · printed p. 293 (PDF p. 303) · Family and Relationships › Prayer for Friendships

- **Printed title:** Prayer based on John 15:13–15
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. John 15:13–14, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Greater love than this no man hath, that a man lay down his life for his friends. You are my friends, if you do the things that I command you. Lord, teach me to love my friends with the selfless love with which You have loved us. Amen.
```

### cpl-0450 · printed p. 296 (PDF p. 306) · WORK AND FINANCES PRAYERS › Prayer for Employment

- **Printed title:** Prayer based on Psalm 90:17
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Psalm 89:17 (Hebrew numbering 90:17), Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
And let the brightness of the Lord our God be upon us: and direct thou the works of our hands over us; yea, the work of our hands do thou direct. Lord, grant me suitable employment and bless the work You entrust to me. Amen.
```

### cpl-0452 · printed p. 297 (PDF p. 307) · WORK AND FINANCES PRAYERS › Prayer While Unemployed

- **Printed title:** Prayer of Trust in Divine Providence
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Matthew 6:33, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Lord, You have said: “Seek ye therefore first the kingdom of God,
and his justice, and all these things shall be added unto you.” In this time without work, I place my needs and the needs of those who depend on me into Your hands. Strengthen my faith and keep me from anxiety. Amen.
```

### cpl-0453 · printed p. 298 (PDF p. 308) · WORK AND FINANCES PRAYERS › Prayer While Unemployed

- **Printed title:** Prayer based on Philippians 4:19
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Philippians 4:19, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
And may my God supply all your want, according to his riches in glory in Christ Jesus. Lord, in this time of unemployment, I trust that You will provide what is necessary for me and for those entrusted to my care. Amen.
```

### cpl-0456 · printed p. 300 (PDF p. 310) · WORK AND FINANCES PRAYERS › 2. Prayer before Work

- **Printed title:** Prayer based on Colossians 3:23
- **Printed text was:** RSV © NCC (adapted) (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Colossians 3:23–24, put in the first person, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Whatsoever I do, may I do it from the heart, as to the Lord, and not to men: knowing that I shall receive of the Lord the reward of inheritance. Lord, help me to begin this work in Your presence. Amen.
```

### cpl-0459 · printed p. 301 (PDF p. 311) · WORK AND FINANCES PRAYERS › Prayer After Work

- **Printed title:** Prayer based on Psalm 128
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Psalm 127:1–2 (Hebrew numbering 128:1–2), Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Blessed are all they that fear the Lord: that walk in his ways.
For thou shalt eat the labours of thy hands: blessed art thou, and it shall be well with thee. Lord, grant that the work of this day may bear good fruit for time and for eternity. Amen.
```

### cpl-0462 · printed p. 303 (PDF p. 313) · WORK AND FINANCES PRAYERS › Prayer for Business

- **Printed title:** Prayer based on Proverbs 16:11
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Proverbs 16:11, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Weight and balance are judgments of the Lord: and his work all the weights of the bag. Lord, grant that all business dealings may be conducted with honesty and justice, as in Your sight. Amen.
```

### cpl-0464 · printed p. 304 (PDF p. 314) · WORK AND FINANCES PRAYERS › Prayer for Success

- **Printed title:** Prayer Based on 1 Corinthians 10:31
- **Printed text was:** RSV © NCC (adapted) (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. 1 Corinthians 10:31, put in the first person, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Whether I eat or drink, or whatsoever else I do, let me do all to the glory of God. May every success be ordered to Your praise, and every effort be an offering to You.
```

### cpl-0465 · printed p. 305 (PDF p. 315) · WORK AND FINANCES PRAYERS › Prayer for Success

- **Printed title:** Prayer based on Psalm 90:17
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Psalm 89:17 (Hebrew numbering 90:17), Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
And let the brightness of the Lord our God be upon us: and direct thou the works of our hands over us; yea, the work of our hands do thou direct. Lord, bless and prosper the work You have given me to do, according to Your holy will. Amen.
```

### cpl-0467 · printed p. 306 (PDF p. 316) · WORK AND FINANCES PRAYERS › Prayer for Financial Wisdom

- **Printed title:** Prayer Based on 1 Timothy 6:17–19
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. 1 Timothy 6:17, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Charge the rich of this world not to be highminded, nor to trust in the uncertainty of riches, but in the living God, who giveth us abundantly all things to enjoy. Lord, teach me to be rich in good works, generous, and ready to share. Amen.
```

### cpl-0468 · printed p. 306 (PDF p. 316) · WORK AND FINANCES PRAYERS › Prayer for Financial Wisdom

- **Printed title:** Prayer based on Proverbs 3:9–10
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Proverbs 3:9–10, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Honour the Lord with thy substance, and give him of the first of all thy fruits: and thy barns shall be filled with abundance. Lord, grant me the wisdom to put You first in the use of all that You have given me. Amen.
```

### cpl-0471 · printed p. 308 (PDF p. 318) · WORK AND FINANCES PRAYERS › Prayer During Debt

- **Printed title:** Prayer based on Romans 13:8
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Romans 13:8, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Owe no man any thing, but to love one another.
Lord, help me to discharge my debts as soon as I am able, and grant that in all things I may walk in justice and charity. Amen.
```

### cpl-0475 · printed p. 310 (PDF p. 320) · WORK AND FINANCES PRAYERS › Prayer for Honest Work

- **Printed title:** Prayer Based on the Parable of the Talents
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Matthew 25:21, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
(Matthew 25:21)
Well done, good and faithful servant, because thou hast been faithful over a few things, I will place thee over many things: enter thou into the joy of thy lord. Lord, help me to be a faithful steward of every talent You have entrusted to me, that I may one day hear these words from You. Amen.
```

### cpl-0477 · printed p. 311 (PDF p. 321) · WORK AND FINANCES PRAYERS › Prayer for Honest Work

- **Printed title:** Prayer Based on Ecclesiastes 3:13
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Ecclesiastes 3:13, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
For every man that eateth and drinketh, and seeth good of his labour, this is the gift of God. Lord, let me receive my daily work as Your gift, and find in it honest satisfaction and thanksgiving. Amen.
```

### cpl-0483 · printed p. 314 (PDF p. 324) · WORK AND FINANCES PRAYERS › Prayer for Employees

- **Printed title:** Prayer based on Ephesians 6:7
- **Printed text was:** RSV © NCC (adapted) (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Ephesians 6:7–8, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Lord, grant that I may serve with a good will, as to the Lord, and not to men: knowing that whatsoever good thing any man shall do, the same shall he receive from the Lord. Amen.
```

### cpl-0486 · printed p. 316 (PDF p. 326) · WORK AND FINANCES PRAYERS › Prayer for Farmers

- **Printed title:** Prayer based on Psalm 104
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Psalm 103:14 (Hebrew numbering 104:14), Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Bringing forth grass for cattle, and herb for the service of men. That thou mayst bring bread out of the earth. Lord, bless the work of farmers and make the earth yield its increase for the good of all. Amen.
```

### cpl-0495 · printed p. 321 (PDF p. 331) · WORK AND FINANCES PRAYERS › Prayer for Emergency Services

- **Printed title:** Prayer based on John 15:13
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. John 15:13, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Greater love than this no man hath, that a man lay down his life for his friends. Lord, bless all who are ready to risk their lives for the safety of others, and grant them the reward of their selfless love. Amen.
```

### cpl-0501 · printed p. 324 (PDF p. 334) · FAITH AND SPIRITUAL GROWTH PRAYERS › Prayer for Love of God

- **Printed title:** Prayer Based on 1 John 4:19
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. 1 John 4:19, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Let us therefore love God, because God first hath loved us.
Lord, increase my love for You each day, that my heart may respond ever more fully to the love You have already given me.
```

### cpl-0507 · printed p. 328 (PDF p. 338) · FAITH AND SPIRITUAL GROWTH PRAYERS › Prayer for Obedience

- **Printed title:** Prayer based on the words of Christ
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Luke 22:42, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Father, if thou wilt, remove this chalice from me: but yet not my will, but thine be done.
```

### cpl-0534 · printed p. 344 (PDF p. 354) · FAITH AND SPIRITUAL GROWTH PRAYERS › Prayer Before Reading Scripture

- **Printed title:** Prayer based on Psalm 119
- **Printed text was:** RSV © NCC / KJV (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Psalm 118:105, 18, 34 (Hebrew numbering 119), Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Thy word is a lamp to my feet, and a light to my paths.
Open thou my eyes: and I will consider the wondrous things of
thy law.
Give me understanding, and I will search thy law; and I will keep it with my whole heart. Amen.
```

### cpl-0549 · printed p. 353 (PDF p. 363) · FAITH AND SPIRITUAL GROWTH PRAYERS › 1. Prayer for Seminarians

- **Printed title:** Prayer for Vocations (based on the words of Christ)
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Matthew 9:37–38, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Lord, You told us: “The harvest indeed is great, but the labourers are few. Pray ye therefore the Lord of the harvest, that he send forth labourers into his harvest.” Strengthen those You have already called to the priesthood, and raise up many more labourers for Your vineyard. Amen.
```

### cpl-0555 · printed p. 357 (PDF p. 367) · FAITH AND SPIRITUAL GROWTH PRAYERS › 2. Prayer for Missionaries

- **Printed title:** Prayer based on the Great Commission
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Matthew 28:19–20, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Going therefore, teach ye all nations; baptizing them in the name of the Father, and of the Son, and of the Holy Ghost. Teaching them to observe all things whatsoever I have commanded you: and behold I am with you all days, even to the consummation of the world. Lord, strengthen all missionaries with this promise of Your presence. Amen.
```

### cpl-0558 · printed p. 359 (PDF p. 369) · FAITH AND SPIRITUAL GROWTH PRAYERS › 2. Prayer for Missionaries

- **Printed title:** Prayer based on the words of Christ
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Matthew 5:14, 16, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
You are the light of the world…
So let your light shine before men, that they may see your good works, and glorify your Father who is in heaven. Lord, make all catechists true lights of faith. Amen.
```

### cpl-0573 · printed p. 368 (PDF p. 378) · THE CHRISTIAN LIFE PRAYERS › Prayer at Noon

- **Printed title:** Prayer Based on Psalm 121:5–6
- **New title:** Prayer Based on Psalm 121(120):5–6
- **Printed text was:** NRSV © 1989 NCC
- **Replacement:** Traditional public-domain wording. Psalm 120:5–6 (Hebrew numbering 121), Douay-Rheims (Challoner), public domain; last line is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
The Lord is thy keeper, the Lord is thy protection upon thy right hand.
The sun shall not burn thee by day: nor the moon by night.
Lord, be my shelter in the heat of this day.
```

### cpl-0586 · printed p. 374 (PDF p. 384) · THE CHRISTIAN LIFE PRAYERS › Prayer Before a Meal

- **Printed title:** Grace Based on Psalm 145
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Psalm 144:15–16 (Hebrew numbering 145:15–16), Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
The eyes of all hope in thee, O Lord: and thou givest them meat in due season. Thou openest thy hand, and fillest with blessing every living creature. Bless us and these Your gifts. Amen.
```

### cpl-0594 · printed p. 379 (PDF p. 389) · THE CHRISTIAN LIFE PRAYERS › Prayer Before Studying

- **Printed title:** Scriptural Petition
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Proverbs 9:10, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
The fear of the Lord is the beginning of wisdom: and the knowledge of the holy is prudence (Proverbs 9:10). Lord, grant me this holy fear and this true knowledge, that all I learn may lead me to You. Amen.
```

### cpl-0596 · printed p. 380 (PDF p. 390) · THE CHRISTIAN LIFE PRAYERS › Prayer Before Exercise

- **Printed title:** Words of St. Paul
- **Printed text was:** NKJV © Thomas Nelson (found during this pass)
- **Replacement:** Traditional public-domain wording. 1 Corinthians 9:27 and Philippians 4:13, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
I chastise my body, and bring it into subjection…
I can do all these things in him who strengtheneth me.
```

### cpl-0598 · printed p. 381 (PDF p. 391) · THE CHRISTIAN LIFE PRAYERS › Prayer Before Important Events

- **Printed title:** Prayer Based on 2 Timothy 1:7
- **Printed text was:** KJV wording (Crown rights in the UK) (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. 2 Timothy 1:7, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
For God hath not given us the spirit of fear: but of power, and of love, and of sobriety. Lord, steady my spirit before this event, and let Your power, not my fear, take the lead.
```

### cpl-0599 · printed p. 381 (PDF p. 391) · THE CHRISTIAN LIFE PRAYERS › Prayer Before Important Events

- **Printed title:** Prayer Based on Joshua 1:9
- **Printed text was:** ESV © Crossway (found during this pass)
- **Replacement:** Traditional public-domain wording. Josue (Joshua) 1:9, Douay-Rheims (Challoner), public domain; last sentence is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Take courage, and be strong. Fear not and be not dismayed: because the Lord thy God is with thee in all things whatsoever thou shalt go to. Lord, steady my heart before this important moment.
```

### cpl-0602 · printed p. 383 (PDF p. 393) · THE CHRISTIAN LIFE PRAYERS › Prayer Before Important Events

- **Printed title:** Jubilate Deo (Psalm 100)
- **Printed text was:** New American Bible © CCD (likely)
- **Replacement:** Traditional public-domain wording. Psalm 99:2–5 (Hebrew numbering 100), Douay-Rheims (Challoner), public domain (the app’s library already uses it).
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
Sing joyfully to God, all the earth: serve ye the Lord with gladness. Come in before his presence with exceeding great joy. Know ye that the Lord he is God: he made us, and not we ourselves. We are his people and the sheep of his pasture. Go ye into his gates with praise, into his courts with hymns: and give glory to him. Praise ye his name: for the Lord is sweet, his mercy endureth for ever, and his truth to generation and generation. Amen.
```

### cpl-0608 · printed p. 386 (PDF p. 396) · THE CHRISTIAN LIFE PRAYERS › Birthday Prayer

- **Printed title:** Prayer Based on Psalm 90:12
- **Printed text was:** RSV/NAB wording (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Psalm 89:12 (Hebrew numbering 90:12), Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Make thy right hand known: and men learned in heart, in wisdom.
Let Your favour be upon me, Lord, and establish the work of my hands for this new year of life.
```

### cpl-0609 · printed p. 387 (PDF p. 397) · THE CHRISTIAN LIFE PRAYERS › Birthday Prayer

- **Printed title:** Priestly Blessing
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Numbers 6:24–26, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
The Lord bless thee, and keep thee.
The Lord shew his face to thee, and have mercy on thee.
The Lord turn his countenance to thee, and give thee peace throughout this new year of your life. Amen.
```

### cpl-0613 · printed p. 390 (PDF p. 400) · TIMES OF LOSS PRAYERS › Prayer at the Death of a Loved One

- **Printed title:** Prayer Based on John 11:25–26
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. John 11:25–26, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
“I am the resurrection and the life,” says the Lord.
“He that believeth in me, although he be dead, shall live: and every one that liveth, and believeth in me, shall not die for ever.” Lord, into Your hands we commend the soul of our beloved, trusting in Your promise of eternal life.
```

### cpl-0632 · printed p. 402 (PDF p. 412) · TIMES OF LOSS PRAYERS › Prayer for Souls in Purgatory

- **Printed title:** De Profundis (Psalm 130) for the Holy Souls
- **Printed text was:** A modern copyrighted psalter (Grail/NABRE-style) (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Psalm 129:1–6 (Hebrew numbering 130), Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Out of the depths I have cried to thee, O Lord: Lord, hear my voice.
Let thy ears be attentive to the voice of my supplication.
If thou, O Lord, wilt mark iniquities: Lord, who shall stand it?
For with thee there is merciful forgiveness: and by reason of thy law, I have waited for thee, O Lord.
My soul hath relied on his word: my soul hath hoped in the Lord. From the morning watch even until night, let Israel hope in the Lord. Amen.
```

### cpl-0654 · printed p. 416 (PDF p. 426) · SOCIETY AND THE WORLD PRAYERS › Prayer for the Sick

- **Printed title:** Prayer Based on James 5:14–15
- **Printed text was:** RSV © NCC (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. James 5:14–15, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Is any man sick among you?
Let him bring in the priests of the church, and let them pray over him, anointing him with oil in the name of the Lord. And the prayer of faith shall save the sick man: and the Lord shall raise him up. Lord, raise up this sick one according to Your will. Amen.
```

### cpl-0658 · printed p. 418 (PDF p. 428) · SOCIETY AND THE WORLD PRAYERS › Prayer for World Leaders

- **Printed title:** Prayer for Those in Authority (inspired by 1 Timothy 2)
- **Printed text was:** NABRE © CCD (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. 1 Timothy 2:2, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
We pray, as the Apostle asks, for kings, and for all that are in high station: that we may lead a quiet and a peaceable life in all piety and chastity. Lord, grant our world leaders the wisdom to govern for the common good, the courage to pursue peace, and the humility to serve rather than dominate. May they protect the dignity of every human person, especially the weakest. Amen.
```

### cpl-0702 · printed p. 446 (PDF p. 456) · Seasonal and Liturgical Prayers › Prayer During Holy Week

- **Printed title:** Short Aspiration Based on Philippians 2:8
- **Printed text was:** RSV/NAB wording (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Philippians 2:8, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
He humbled himself, becoming obedient unto death, even to the death of the cross. Lord, may I follow You in humble obedience this Holy Week.
```

### cpl-0705 · printed p. 448 (PDF p. 458) · Seasonal and Liturgical Prayers › Prayer for Palm Sunday

- **Printed title:** Short Palm Sunday Aspiration
- **Printed text was:** RSV wording (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Matthew 21:9, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Hosanna to the son of David: Blessed is he that cometh in the name of the Lord. Amen.
```

### cpl-0729 · printed p. 458 (PDF p. 468) · Seasonal and Liturgical Prayers › Prayer for All Souls’ Day

- **Printed title:** Prayer Based on Wisdom 3:1–3
- **Printed text was:** RSV/NAB wording (found while translating the remaining chapters)
- **Replacement:** Traditional public-domain wording. Wisdom 3:1–3, Douay-Rheims (Challoner), public domain; the rest is the book’s own wording.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
But the souls of the just are in the hand of God, and the torment of death shall not touch them. In the sight of the unwise they seemed to die… but they are in peace. Lord, grant this peace to all the faithful departed.
```


## Texts whose owner could not be traced, and the Book of Common Prayer General Thanksgiving (treated as copyrighted; replaced 25 Nov) (54)

### cpl-0023 · printed p. 25 (PDF p. 35) · Strength, Courage and Endurance › 1. Prayer for Strength

- **Printed title:** Let Nothing Disturb You (St. Teresa of Ávila)
- **Printed text was:** Modern English translation, translator untraced (owner untraced, so treated as copyrighted)
- **Replacement:** Fresh translation from the original (ours, may be used in the book). St Teresa of Ávila (1515–1582), “Nada te turbe, nada te espante”, found in her breviary.
- **Credit line in the app:** Our translation from the Spanish (St Teresa of Ávila)

```text
Let nothing disturb you, let nothing frighten you.
All things pass:
God does not change.
Patience obtains everything.
Whoever has God lacks nothing;
God alone suffices.
```

**New note (“About this prayer”):** St Teresa of Ávila kept these lines in her breviary: everything passes, God does not change, and whoever has God lacks nothing. The book prints a modern English translation whose translator could not be traced, so the app gives the app’s own translation of her Spanish.

### cpl-0029 · printed p. 30 (PDF p. 40) · Strength, Courage and Endurance › 3. Prayer for Perseverance

- **Printed title:** Prayer for Perseverance in Grace (St. Alphonsus Liguori)
- **New title:** Perseverance in Grace (John 16 and Matthew 24)
- **Printed text was:** English prayer printed as St Alphonsus Liguori’s prayer for perseverance; translation untraced (it reads like a 20th-century Raccolta translation) (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. John 16:23 and Matthew 24:13, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
Amen, amen I say to you: if you ask the Father any thing in my name, he will give it you. But he that shall persevere to the end, he shall be saved.
```

**New note (“About this prayer”):** St Alphonsus built his teaching on prayer for final perseverance on Christ’s promise that the Father will give whatever we ask in His name; the app gives that promise with Christ’s words on persevering to the end. The book’s English translation of the saint’s prayer could not be traced, so it is treated as copyrighted.

### cpl-0033 · printed p. 34 (PDF p. 44) · Strength, Courage and Endurance › 4. Prayer for Endurance

- **Printed title:** Prayer of Abandonment (St. Charles de Foucauld)
- **Printed text was:** Modern English translation, translator untraced (owner untraced, so treated as copyrighted)
- **Replacement:** Fresh translation from the original (ours, may be used in the book). St Charles de Foucauld (1858–1916), “Mon Père, je m’abandonne à toi”.
- **Credit line in the app:** Our translation from the French (St Charles de Foucauld)

```text
My Father, I abandon myself to you; do with me what you please.
Whatever you do with me, I thank you:
I am ready for everything, I accept everything.
Provided that your will is done in me and in all your creatures,
I desire nothing else, my God.
I put my soul into your hands;
I give it to you, my God, with all the love of my heart, because I love you, and because for me it is a need of love to give myself, to put myself into your hands without measure, with infinite confidence, for you are my Father.
```

**New note (“About this prayer”):** St Charles de Foucauld’s prayer of abandonment, drawn from his meditations: a complete handing over of oneself to the Father, with Jesus’ last words on the cross, “Into your hands I commend my spirit.” The book prints a modern English translation whose translator could not be traced, so the app gives the app’s own translation of the French.

### cpl-0050 · printed p. 51 (PDF p. 61) · Strength, Courage and Endurance › 10. Prayer When Feeling Weak

- **Printed title:** The Little Way (St. Thérèse of Lisieux)
- **Printed text was:** English translation of Story of a Soul (1912 or later), translator’s rights untraced (owner untraced, so treated as copyrighted)
- **Replacement:** Fresh translation from the original (ours, may be used in the book). St Thérèse of Lisieux (1873–1897), Manuscript C (Story of a Soul), the “little way” and the lift.
- **Credit line in the app:** Our translation from the French (St Thérèse of Lisieux)

```text
I want to look for a way of going to Heaven by a little way, very straight, very short, a little way that is quite new. We are in an age of inventions; now there is no need to climb the steps of a staircase, for in the houses of the rich a lift does it better. I too would like to find a lift to raise me up to Jesus, for I am too little to climb the rough stairway of perfection. … The lift that is to raise me up to Heaven is your arms, O Jesus! For that I have no need to grow up; on the contrary, I must stay little, and become so more and more.
```

**New note (“About this prayer”):** St Thérèse describes her “little way”: instead of climbing the steep stairs of perfection, she lets Jesus lift her in His arms like the new lifts of her day. The book prints an English translation whose rights could not be confirmed, so the app gives the app’s own translation of her French.

### cpl-0079 · printed p. 88 (PDF p. 98) · MENTAL AND EMOTIONAL WELLBEING PRAYERS › Prayer for Depression

- **Printed title:** Prayer against Depression (Saint Ignatius of Loyola)
- **New title:** Prayer in Darkness (Psalms 41, 22 and 26)
- **Printed text was:** Modern English prayer attributed to St Ignatius of Loyola; no original found (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Psalms 41:6–7, 22:4 and 26:1 (Douay numbering), Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
Why art thou sad, O my soul? and why dost thou trouble me? Hope in God, for I will still give praise to him: the salvation of my countenance, and my God. For though I should walk in the midst of the shadow of death, I will fear no evils, for thou art with me. Thy rod and thy staff, they have comforted me. The Lord is my light and my salvation, whom shall I fear? The Lord is the protector of my life: of whom shall I be afraid?
```

**New note (“About this prayer”):** Three psalms for when everything seems dark: the soul that asks itself why it is sad, the shadow of death walked through with the Lord, and the Lord as light and salvation. The book prints a modern prayer whose author or translator could not be traced, so it is treated as copyrighted and the app gives this Scripture passage instead.

### cpl-0080 · printed p. 89 (PDF p. 99) · MENTAL AND EMOTIONAL WELLBEING PRAYERS › Prayer for Depression

- **Printed title:** Prayer to St. Dymphna (Patron Saint of Mental Illness and Nervous Disorders)
- **New title:** Prayer for the Troubled in Mind (Psalms 33 and 146), with St Dymphna
- **Printed text was:** 20th-century prayer to St Dymphna (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Psalms 33:19 and 146:3 (Douay numbering), with the invocation of St Dymphna, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
The Lord is nigh unto them that are of a contrite heart: and he will save the humble of spirit. Who healeth the broken of heart, and bindeth up their bruises. Saint Dymphna, pray for us.
```

**New note (“About this prayer”):** The Lord is near to the broken-hearted and binds up their wounds; St Dymphna is the traditional patron of those with mental illness. The book prints a modern prayer whose author or translator could not be traced, so it is treated as copyrighted and the app gives this Scripture passage instead.

### cpl-0081 · printed p. 90 (PDF p. 100) · MENTAL AND EMOTIONAL WELLBEING PRAYERS › Prayer for Depression

- **Printed title:** Stay with Me, Lord (Prayer After Holy Communion)
- **New title:** Stay with Us, Lord (Luke 24 and John 15)
- **Printed text was:** English translation of the prayer attributed to St Pio of Pietrelcina, translator untraced (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Luke 24:29 and John 15:4–5, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
Stay with us, because it is towards evening, and the day is now far spent. Abide in me, and I in you. As the branch cannot bear fruit of itself, unless it abide in the vine, so neither can you, unless you abide in me. I am the vine: you the branches: he that abideth in me, and I in him, the same beareth much fruit: for without me you can do nothing.
```

**New note (“About this prayer”):** The disciples at Emmaus beg the risen Lord to stay with them, and in John 15 He asks us to abide in Him as branches in the vine. The book prints a modern prayer whose author or translator could not be traced, so it is treated as copyrighted and the app gives this Scripture passage instead.

### cpl-0083 · printed p. 92 (PDF p. 102) · MENTAL AND EMOTIONAL WELLBEING PRAYERS › Prayer for Anxiety

- **Printed title:** The Prayer of St. Francis de Sales
- **New title:** Do Not Fear Tomorrow (Matthew 6, 1 Peter 5 and Isaiah 41)
- **Printed text was:** English version of a letter of St Francis de Sales, translator untraced (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Matthew 6:34, 1 Peter 5:7 and Isaiah 41:10, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
Be not therefore solicitous for tomorrow; for the morrow will be solicitous for itself. Sufficient for the day is the evil thereof. Casting all your care upon him, for he hath care of you. Fear not, for I am with thee: turn not aside, for I am thy God: I have strengthened thee, and have helped thee, and the right hand of my just one hath upheld thee.
```

**New note (“About this prayer”):** Christ tells us not to be anxious about tomorrow, St Peter tells us to cast every care on God, and Isaiah hears God promise to hold us up. The book prints a modern prayer whose author or translator could not be traced, so it is treated as copyrighted and the app gives this Scripture passage instead.

### cpl-0084 · printed p. 93 (PDF p. 103) · MENTAL AND EMOTIONAL WELLBEING PRAYERS › Prayer for Anxiety

- **Printed title:** Let Nothing Disturb You (Nada Te Turbe) — St. Teresa of Ávila
- **Printed text was:** Modern English translation, translator untraced (owner untraced, so treated as copyrighted); same text as cpl-0023
- **Replacement:** Fresh translation from the original (ours, may be used in the book). St Teresa of Ávila (1515–1582), “Nada te turbe, nada te espante”, found in her breviary.
- **Credit line in the app:** Our translation from the Spanish (St Teresa of Ávila)

```text
Let nothing disturb you,
let nothing frighten you,
all things pass:
God does not change.
Patience obtains everything.
Whoever has God lacks nothing;
God alone suffices.
```

**New note (“About this prayer”):** St Teresa of Ávila’s lines from her breviary (printed a second time in the book, here for anxious moments): everything passes, God does not change, and whoever has God lacks nothing. The book prints a modern English translation whose translator could not be traced, so the app gives the app’s own translation of her Spanish, as for cpl-0023.

### cpl-0088 · printed p. 102 (PDF p. 112) · MENTAL AND EMOTIONAL WELLBEING PRAYERS › Prayer for Panic

- **Printed title:** Prayer of St. Anselm — Seeking God Amid Fear
- **Printed text was:** Modern English translation of the Proslogion, translator untraced (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. St Anselm of Canterbury (1033–1109), Proslogion, chapter 1.
- **Credit line in the app:** St Anselm, Proslogion 1, translated by S. N. Deane (1903), public domain

```text
Teach me to seek Thee, and reveal Thyself to me when I seek Thee; for I cannot seek Thee, except Thou teach me, nor find Thee, except Thou reveal Thyself. Let me seek Thee in longing, let me long for Thee in seeking; let me find Thee in love, and love Thee in finding.
```

**New note (“About this prayer”):** The close of the first chapter of St Anselm’s Proslogion, a prayer of someone who longs for God and fears He is far away. The book prints a modern translation whose translator could not be traced, so the app gives Deane’s 1903 public-domain translation, as in “Teach Me to Seek Thee” (cpl-0044).

### cpl-0092 · printed p. 105 (PDF p. 115) · MENTAL AND EMOTIONAL WELLBEING PRAYERS › Prayer for Stress

- **Printed title:** Prayer of Abandonment — St. Charles de Foucauld
- **Printed text was:** Modern English translation, translator untraced (owner untraced, so treated as copyrighted); same text as cpl-0033
- **Replacement:** Fresh translation from the original (ours, may be used in the book). St Charles de Foucauld (1858–1916), “Mon Père, je m’abandonne à toi”.
- **Credit line in the app:** Our translation from the French (St Charles de Foucauld)

```text
My Father,
I abandon myself to you; do with me what you please.
Whatever you do with me, I thank you.
I am ready for everything, I accept everything.
Provided that your will is done in me and in all your creatures,
I desire nothing else, my God.
I put my soul into your hands; I give it to you, my God, with all the love of my heart, because I love you, and because for me it is a need of love to give myself, to put myself into your hands without measure, with infinite confidence, for you are my Father. Amen.
```

**New note (“About this prayer”):** St Charles de Foucauld’s prayer of abandonment (printed a second time in the book, here for times of worry): a complete handing over of oneself to the Father. The book prints a modern English translation whose translator could not be traced, so the app gives the app’s own translation of the French, as for cpl-0033.

### cpl-0096 · printed p. 109 (PDF p. 119) · MENTAL AND EMOTIONAL WELLBEING PRAYERS › Prayer for Stress

- **Printed title:** Prayer of Abandonment to Divine Providence
- **New title:** Abandonment to Providence (Matthew 6 and Psalm 54)
- **Printed text was:** Modern English prayer attributed to Jean-Pierre de Caussade, SJ; no original found (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Matthew 6:31–33 and Psalm 54:23 (Douay numbering), Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
Be not solicitous therefore, saying, What shall we eat: or what shall we drink, or wherewith shall we be clothed? For after all these things do the heathens seek. For your Father knoweth that you have need of all these things. Seek ye therefore first the kingdom of God, and his justice, and all these things shall be added unto you. Cast thy care upon the Lord, and he shall sustain thee: he shall not suffer the just to waver for ever.
```

**New note (“About this prayer”):** Christ’s teaching on trusting the Father’s providence, and the psalm that tells us to cast our care upon the Lord. The book prints a modern prayer whose author or translator could not be traced, so it is treated as copyrighted and the app gives this Scripture passage instead.

### cpl-0103 · printed p. 116 (PDF p. 126) · MENTAL AND EMOTIONAL WELLBEING PRAYERS › Prayer for Loneliness

- **Printed title:** Prayer of Trust by St. Claude de la Colombière
- **New title:** Prayer of Trust (Psalms 61 and 4)
- **Printed text was:** Modern English translation of St Claude de la Colombière’s act of confidence, translator untraced (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Psalms 61:2–3, 8–9 and 4:10 (Douay numbering), Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
Shall not my soul be subject to God? for from him is my salvation. For he is my God and my saviour: he is my protector, I shall be moved no more. In God is my salvation and my glory: he is the God of my help, and my hope is in God. Trust in him, all ye congregation of people: pour out your hearts before him. God is our helper for ever. For thou, O Lord, singularly hast settled me in hope.
```

**New note (“About this prayer”):** The psalmist rests his whole hope in God; the last line, “Thou, O Lord, singularly hast settled me in hope”, is the verse St Claude de la Colombière quotes in his act of confidence (see cpl-0071). The book prints a modern prayer whose author or translator could not be traced, so it is treated as copyrighted and the app gives this Scripture passage instead.

### cpl-0111 · printed p. 124 (PDF p. 134) · MENTAL AND EMOTIONAL WELLBEING PRAYERS › Prayer for Heartbreak

- **Printed title:** Prayer for Consolation in Tribulation – St. Augustine
- **New title:** Consolation in Tribulation (2 Corinthians 1 and Psalm 45)
- **Printed text was:** Modern English prayer attributed to St Augustine; no original found (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. 2 Corinthians 1:3–4 and Psalm 45:2 (Douay numbering), Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
Blessed be the God and Father of our Lord Jesus Christ, the Father of mercies, and the God of all comfort. Who comforteth us in all our tribulation; that we also may be able to comfort them who are in all distress, by the exhortation wherewith we also are exhorted by God. Our God is our refuge and strength: a helper in troubles, which have found us exceedingly.
```

**New note (“About this prayer”):** St Paul blesses the God of all comfort who comforts us in every tribulation, and the psalm calls God our refuge and strength. The book prints a modern prayer whose author or translator could not be traced, so it is treated as copyrighted and the app gives this Scripture passage instead.

### cpl-0112 · printed p. 124 (PDF p. 134) · MENTAL AND EMOTIONAL WELLBEING PRAYERS › Prayer After Betrayal

- **Printed title:** Prayer for Enemies and Betrayers – St. Francis de Sales
- **New title:** Prayer for Enemies (Luke 6 and Colossians 3)
- **Printed text was:** Modern English prayer attributed to St Francis de Sales; no original found (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Luke 6:27–28 and Colossians 3:13, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
But I say to you that hear: Love your enemies, do good to them that hate you. Bless them that curse you, and pray for them that calumniate you. Bearing with one another, and forgiving one another, if any have a complaint against another: even as the Lord hath forgiven you, so do you also.
```

**New note (“About this prayer”):** Christ commands us to love and pray for our enemies, and St Paul to forgive as the Lord has forgiven us. The book prints a modern prayer whose author or translator could not be traced, so it is treated as copyrighted and the app gives this Scripture passage instead.

### cpl-0119 · printed p. 130 (PDF p. 140) · MENTAL AND EMOTIONAL WELLBEING PRAYERS › Prayer for Hope

- **Printed title:** Prayer for Hope Amid Trials – St. Thomas Aquinas
- **New title:** Hope amid Trials (Romans 5 and Psalm 26)
- **Printed text was:** Modern English prayer attributed to St Thomas Aquinas; no original found (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Romans 5:3–5 and Psalm 26:14 (Douay numbering), Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
And not only so; but we glory also in tribulations, knowing that tribulation worketh patience; and patience trial; and trial hope; and hope confoundeth not: because the charity of God is poured forth in our hearts, by the Holy Ghost, who is given to us. Expect the Lord, do manfully, and let thy heart take courage, and wait thou for the Lord.
```

**New note (“About this prayer”):** St Paul shows how tribulation leads through patience to a hope that does not disappoint, and the psalm bids us take courage and wait for the Lord. The book prints a modern prayer whose author or translator could not be traced, so it is treated as copyrighted and the app gives this Scripture passage instead.

### cpl-0121 · printed p. 131 (PDF p. 141) · MENTAL AND EMOTIONAL WELLBEING PRAYERS › Prayer for Joy

- **Printed title:** Prayer to St. Philip Neri (Patron of Joy)
- **New title:** Prayer for Joy (Philippians 4), with St Philip Neri
- **Printed text was:** Modern prayer to St Philip Neri (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Philippians 4:4–7, with the invocation of St Philip Neri, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
Rejoice in the Lord always; again, I say, rejoice. Let your modesty be known to all men. The Lord is nigh. Be nothing solicitous; but in every thing, by prayer and supplication, with thanksgiving, let your petitions be made known to God. And the peace of God, which surpasseth all understanding, keep your hearts and minds in Christ Jesus. Saint Philip Neri, pray for us.
```

**New note (“About this prayer”):** St Paul’s call to rejoice always, for the Lord is near, the passage the book’s prayer is built on; St Philip Neri is the saint of Christian joy. The book prints a modern prayer whose author or translator could not be traced, so it is treated as copyrighted and the app gives this Scripture passage instead.

### cpl-0123 · printed p. 132 (PDF p. 142) · MENTAL AND EMOTIONAL WELLBEING PRAYERS › Prayer for Joy

- **Printed title:** Prayer of St. Gregory the Great for Easter Joy
- **New title:** Easter Collect (Roman Missal)
- **Printed text was:** Modern English text attributed to St Gregory the Great; translation and attribution untraced (owner untraced, so treated as copyrighted)
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Roman Missal (1962), Easter Sunday, collect “Deus, qui hodierna die per Unigenitum tuum aeternitatis nobis aditum, devicta morte, reserasti”.
- **Credit line in the app:** Our translation from the Latin (Roman Missal)

```text
O God, who on this day, through Your only-begotten Son, conquered death and opened to us the gate of eternity: accompany with Your help the prayers which You inspire by going before us. Through the same Christ our Lord. Amen.
```

**New note (“About this prayer”):** The Collect of Easter Sunday, found already in the Gregorian Sacramentary: on this day Christ conquered death and opened the gate of eternal life. The book prints a modern English prayer attributed to St Gregory the Great whose source could not be traced, so the app gives this ancient Easter prayer in its own translation from the Latin.

### cpl-0124 · printed p. 133 (PDF p. 143) · MENTAL AND EMOTIONAL WELLBEING PRAYERS › Prayer Against Despair

- **Printed title:** Prayer of St. Claude de la Colombière for Those Suffering Despair
- **New title:** Against Despair (Ezekiel 33 and 1 Timothy 1)
- **Printed text was:** Modern English translation of words of St Claude de la Colombière, translator untraced (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Ezekiel 33:11 and 1 Timothy 1:15–16, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
As I live, saith the Lord God, I desire not the death of the wicked, but that the wicked turn from his way, and live. A faithful saying, and worthy of all acceptation, that Christ Jesus came into this world to save sinners, of whom I am the chief. But for this cause have I obtained mercy: that in me first Christ Jesus might shew forth all patience, for the information of them that shall believe in him unto life everlasting.
```

**New note (“About this prayer”):** God desires that the sinner turn and live, and St Paul, “the chief of sinners”, says he obtained mercy as an example of Christ’s patience, the same thought as St Claude de la Colombière’s words in the book. The book prints a modern prayer whose author or translator could not be traced, so it is treated as copyrighted and the app gives this Scripture passage instead.

### cpl-0131 · printed p. 138 (PDF p. 148) · MENTAL AND EMOTIONAL WELLBEING PRAYERS › Prayer for Rest

- **Printed title:** Night Prayer of St. Bridget of Sweden
- **New title:** Night Prayer (Psalms 138 and 4)
- **Printed text was:** Modern English prayer attributed to St Bridget of Sweden, translator untraced (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Psalms 138:11–12 and 4:9–10 (Douay numbering), Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
And I said: Perhaps darkness shall cover me: and night shall be my light in my pleasures. But darkness shall not be dark to thee, and night shall be light as day: the darkness thereof, and the light thereof are alike to thee. In peace in the selfsame I will sleep, and I will rest: for thou, O Lord, singularly hast settled me in hope.
```

**New note (“About this prayer”):** For God the night is as bright as the day, and the psalm of Compline ends: in peace I will sleep and rest, for the Lord has settled me in hope. The book prints a modern prayer whose author or translator could not be traced, so it is treated as copyrighted and the app gives this Scripture passage instead.

### cpl-0133 · printed p. 139 (PDF p. 149) · MENTAL AND EMOTIONAL WELLBEING PRAYERS › Prayer for Better Sleep

- **Printed title:** Traditional Prayer for Peaceful Sleep
- **Printed text was:** English translation from an Eastern prayer book, translator untraced (owner untraced, so treated as copyrighted)
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Byzantine prayers before sleep, fifth prayer, as printed in the Church Slavonic prayer book: “Господи Боже наш, еже согреших во дни сем словом, делом и помышлением”.
- **Credit line in the app:** Our translation from the Church Slavonic (Byzantine evening prayers)

```text
O Lord our God, in whatever I have sinned this day in word, deed and thought, forgive me, for you are good and love mankind. Give me peaceful and untroubled sleep. Send your guardian angel to shelter me and guard me from all evil. For you are the guardian of our souls and bodies, and to you we give glory, to the Father and to the Son and to the Holy Spirit, now and for ever, and to the ages of ages. Amen.
```

**New note (“About this prayer”):** A prayer from the Byzantine prayers before sleep, used by Eastern Catholics and Orthodox alike: forgiveness for the day, peaceful sleep and the protection of the guardian angel. The book prints an English translation whose translator could not be traced, so the app gives its own translation of the prayer as printed in the Church Slavonic prayer book.

### cpl-0335 · printed p. 238 (PDF p. 248) · GRATITUDE AND THANKSGIVING PRAYERS › Prayer of Thanksgiving

- **Printed title:** Prayer of General Thanksgiving
- **New title:** Prayer of General Thanksgiving (Psalm 102)
- **Printed text was:** Book of Common Prayer (1662), General Thanksgiving, modernised (Crown rights in the UK)
- **Replacement:** Traditional public-domain wording. Psalm 102:1–4 (Psalm 103 in other numbering), Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
Bless the Lord, O my soul: and let all that is within me bless his holy name. Bless the Lord, O my soul, and never forget all he hath done for thee. Who forgiveth all thy iniquities: who healeth all thy diseases. Who redeemeth thy life from destruction: who crowneth thee with mercy and compassion. Amen.
```

**New note (“About this prayer”):** The Psalms’ own general thanksgiving: bless the Lord and forget none of His benefits, for He forgives, heals, redeems and crowns us with mercy. The book prints a modernised form of the General Thanksgiving of the Book of Common Prayer, whose text is under Crown rights in the United Kingdom, so the app gives this psalm instead.

### cpl-0393 · printed p. 264 (PDF p. 274) · HOPE AND JOY PRAYERS › Prayer for Optimism

- **Printed title:** Words of St. Thérèse of Lisieux on Providence
- **New title:** On Providence (Romans 8, 2 Corinthians 12)
- **Printed text was:** English quotation attributed to St Thérèse of Lisieux in a modern translation (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Romans 8:28 and 2 Corinthians 12:9, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
And we know that to them that love God, all things work together unto good, to such as, according to his purpose, are called to be saints. And he said to me: My grace is sufficient for thee; for power is made perfect in infirmity.
```

**New note (“About this prayer”):** St Thérèse’s “everything is a grace” rests on these two sayings of St Paul: all things work together for good for those who love God, and God’s power is made perfect in our weakness. The book quotes her in a modern English translation that could not be traced, so the app gives the Scripture instead.

### cpl-0499 · printed p. 323 (PDF p. 333) · FAITH AND SPIRITUAL GROWTH PRAYERS › Prayer for Love of God

- **Printed title:** Prayer of St. Francis de Sales
- **New title:** Love of God (Psalm 33 and Mark 12)
- **Printed text was:** Modern English prayer attributed to St Francis de Sales; no original found (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Psalm 33:9 (Douay numbering) and Mark 12:30, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
O taste, and see that the Lord is sweet: blessed is the man that hopeth in him. And thou shalt love the Lord thy God, with thy whole heart, and with thy whole soul, and with thy whole mind, and with thy whole strength. This is the first commandment.
```

**New note (“About this prayer”):** The psalm invites us to taste the Lord’s goodness, and Christ gives the first commandment: to love God with all our heart, soul, mind and strength. The book gives this prayer under a saint’s name, but no original could be found in the saint’s writings and the English could not be traced, so it is treated as copyrighted and the app gives this Scripture passage instead.

### cpl-0503 · printed p. 325 (PDF p. 335) · FAITH AND SPIRITUAL GROWTH PRAYERS › Prayer for Charity

- **Printed title:** Prayer of St. Thérèse of Lisieux
- **New title:** The Fire of Charity (Luke 12 and John 13)
- **Printed text was:** Modern English prayer attributed to St Thérèse of Lisieux; no original found (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Luke 12:49 and John 13:34, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
I am come to cast fire on the earth; and what will I, but that it be kindled? A new commandment I give unto you: That you love one another, as I have loved you, that you also love one another.
```

**New note (“About this prayer”):** Christ came to kindle the fire of His love on earth, and commands us to love one another as He has loved us. The book gives this prayer under a saint’s name, but no original could be found in the saint’s writings and the English could not be traced, so it is treated as copyrighted and the app gives this Scripture passage instead.

### cpl-0508 · printed p. 328 (PDF p. 338) · FAITH AND SPIRITUAL GROWTH PRAYERS › Prayer for Holiness

- **Printed title:** Prayer of St. Alphonsus Liguori
- **New title:** Give Me Your Heart (Proverbs 23 and Psalms)
- **Printed text was:** Modern English prayer attributed to St Alphonsus Liguori; no original found (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Proverbs 23:26, Psalm 118:36 and Psalm 142:10 (Douay numbering), Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
My son, give me thy heart: and let thy eyes keep my ways. Incline my heart into thy testimonies and not to covetousness. Teach me to do thy will, for thou art my God.
```

**New note (“About this prayer”):** God asks for the heart, and the psalmist asks Him to turn it toward His will and away from greed. The book gives this prayer under a saint’s name, but no original could be found in the saint’s writings and the English could not be traced, so it is treated as copyrighted and the app gives this Scripture passage instead.

### cpl-0515 · printed p. 332 (PDF p. 342) · FAITH AND SPIRITUAL GROWTH PRAYERS › Prayer Before Mass

- **Printed title:** Prayer of St. Ambrose before Mass
- **Printed text was:** Modern English excerpt of the prayer of St Ambrose before Mass, translator untraced (owner untraced, so treated as copyrighted)
- **Replacement:** Fresh translation from the original (ours, may be used in the book). Prayer before Mass attributed to St Ambrose, “Ad mensam dulcissimi convivii tui, pie Domine Iesu Christe” (opening; in the Roman Missal’s preparation for Mass).
- **Credit line in the app:** Our translation from the Latin

```text
To the table of Your most sweet banquet, O loving Lord Jesus Christ, I, a sinner, presuming nothing on my own merits but trusting in Your mercy and goodness, fear and tremble to approach. Amen.
```

**New note (“About this prayer”):** The opening of the prayer before Mass long attributed to St Ambrose and printed among the priest’s prayers of preparation in the Roman Missal. The book prints an excerpt in a modern English translation that could not be traced, so the app gives the opening in its own translation from the Latin.

### cpl-0530 · printed p. 342 (PDF p. 352) · FAITH AND SPIRITUAL GROWTH PRAYERS › Prayer After Holy Communion

- **Printed title:** Prayer of St. Thomas Aquinas after
- **New title:** Prayer of St. Thomas Aquinas after Communion
- **Printed text was:** Devotional English translation of the same prayer, translator untraced (owner untraced, so treated as copyrighted); the heading word “Communion” had also run into the text
- **Replacement:** Fresh translation from the original (ours, may be used in the book). St Thomas Aquinas (1225–1274), thanksgiving after Mass, “Gratias tibi ago, Domine sancte, Pater omnipotens, aeterne Deus”, second half from “Sit mihi armatura fidei”.
- **Credit line in the app:** Our translation from the Latin (St Thomas Aquinas)

```text
May it be for me an armour of faith and a shield of good will. May it empty me of my vices and root out evil desire and lust; may it increase in me charity and patience, humility and obedience, and every virtue; may it be a firm defence against the snares of all my enemies, visible and invisible, and the perfect stilling of all my impulses, of the flesh and of the spirit; may it be a firm clinging to you, the one true God, and the happy fulfilment of my end. And I pray you to be pleased to bring me, a sinner, to that unspeakable banquet where you, with your Son and the Holy Spirit, are to your saints true light, full contentment, everlasting joy, perfect gladness and complete happiness. Through the same Christ our Lord. Amen.
```

**New note (“About this prayer”):** The second half of St Thomas Aquinas’ thanksgiving after Mass (the opening is on the previous page): that Holy Communion may be armour and shield, root out vice, grow every virtue and bring the soul at last to the banquet of heaven. The book prints an English translation whose translator could not be traced, so the app gives its own translation of the Latin.

### cpl-0533 · printed p. 344 (PDF p. 354) · FAITH AND SPIRITUAL GROWTH PRAYERS › Prayer Before Reading Scripture

- **Printed title:** Prayer of St. John Chrysostom before Reading Scripture
- **New title:** Before Reading Scripture (Luke 24, Psalm 118, Romans 15)
- **Printed text was:** Modern English prayer attributed to St John Chrysostom; no original found (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Luke 24:45, Psalm 118:125 (Douay numbering) and Romans 15:4, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
Then he opened their understanding, that they might understand the scriptures. I am thy servant: give me understanding that I may know thy testimonies. For what things soever were written, were written for our learning: that through patience and the comfort of the scriptures, we might have hope.
```

**New note (“About this prayer”):** The risen Christ opens the disciples’ minds to understand the Scriptures; the psalmist asks for understanding; and St Paul says the Scriptures were written to give us hope. The book gives this prayer under a saint’s name, but no original could be found in the saint’s writings and the English could not be traced, so it is treated as copyrighted and the app gives this Scripture passage instead.

### cpl-0537 · printed p. 346 (PDF p. 356) · FAITH AND SPIRITUAL GROWTH PRAYERS › Prayer for Vocations

- **Printed title:** Prayer of St. John Vianney for Vocations
- **New title:** Pastors after God’s Heart (Jeremiah 3)
- **Printed text was:** Modern English prayer attributed to St John Vianney; no original found (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Jeremiah 3:15, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
And I will give you pastors according to my own heart, and they shall feed you with knowledge and doctrine.
```

**New note (“About this prayer”):** God’s promise to give His people shepherds after His own heart, the verse St John Paul II chose to open his letter on the formation of priests. The book gives this prayer under a saint’s name, but no original could be found in the saint’s writings and the English could not be traced, so it is treated as copyrighted and the app gives this Scripture passage instead.

### cpl-0538 · printed p. 346 (PDF p. 356) · FAITH AND SPIRITUAL GROWTH PRAYERS › 1. Prayer for Priests

- **Printed title:** 1. Prayer for Priests
- **New title:** Prayer for Priests (Psalm 131 and Hebrews 5)
- **Printed text was:** 20th-century prayer for priests (“O Jesus, Eternal Priest, keep Thy priests…”) (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Psalm 131:9, 16 (Douay numbering) and Hebrews 5:1–2, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
Let thy priests be clothed with justice: and let thy saints rejoice. I will clothe her priests with salvation: and her saints shall rejoice with exceeding great joy. For every high priest taken from among men, is ordained for men in the things that appertain to God, that he may offer up gifts and sacrifices for sins: who can have compassion on them that are ignorant and that err: because he himself also is compassed with infirmity.
```

**New note (“About this prayer”):** The psalm asks that God’s priests be clothed with justice and salvation, and Hebrews describes the priest taken from among men who can have compassion because he too is weak. The book prints a modern prayer whose author or translator could not be traced, so it is treated as copyrighted and the app gives this Scripture passage instead.

### cpl-0539 · printed p. 347 (PDF p. 357) · FAITH AND SPIRITUAL GROWTH PRAYERS › 1. Prayer for Priests

- **Printed title:** Prayer of St. Thérèse of Lisieux for Priests
- **New title:** Prayer for Priests (1 Peter 5)
- **Printed text was:** 20th-century prayer for priests attributed to St Thérèse of Lisieux; not found in her writings (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. 1 Peter 5:2–4, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
Feed the flock of God which is among you, taking care of it, not by constraint, but willingly, according to God: not for filthy lucre’s sake, but voluntarily: neither as lording it over the clergy, but being made a pattern of the flock from the heart. And when the prince of pastors shall appear, you shall receive a never fading crown of glory.
```

**New note (“About this prayer”):** St Peter’s charge to the shepherds of the Church, with the promise of the unfading crown of glory. St Thérèse did pray and offer her life for priests, but the prayer printed in the book is not found in her writings and its author could not be traced, so the app gives this Scripture passage instead.

### cpl-0540 · printed p. 348 (PDF p. 358) · FAITH AND SPIRITUAL GROWTH PRAYERS › 1. Prayer for Priests

- **Printed title:** Prayer from the Raccolta for Priests
- **New title:** Keep Them from Evil (John 17)
- **Printed text was:** 20th-century verse prayer for priests (“Keep them, I pray Thee, dearest Lord”), printed as from the Raccolta (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. John 17:15, 17, 19, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
I pray not that thou shouldst take them out of the world, but that thou shouldst keep them from evil. Sanctify them in truth. Thy word is truth. And for them do I sanctify myself, that they also may be sanctified in truth.
```

**New note (“About this prayer”):** Christ’s own prayer for His apostles at the Last Supper: not that they be taken out of the world, but kept from evil and sanctified in truth. The book prints a modern prayer whose author or translator could not be traced, so it is treated as copyrighted and the app gives this Scripture passage instead.

### cpl-0546 · printed p. 351 (PDF p. 361) · FAITH AND SPIRITUAL GROWTH PRAYERS › Prayer for the Pope

- **Printed title:** Traditional Prayer for the Pope (Raccolta)
- **New title:** Prayer for the Pope (Luke 22 and Matthew 16)
- **Printed text was:** English translation of a Raccolta prayer for the Pope (20th-century translation) (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Luke 22:32 and Matthew 16:18, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
But I have prayed for thee, that thy faith fail not: and thou, being once converted, confirm thy brethren. And I say to thee: That thou art Peter; and upon this rock I will build my church, and the gates of hell shall not prevail against it.
```

**New note (“About this prayer”):** Christ prays for Peter that his faith may not fail, and builds His Church on him. The book prints a modern prayer whose author or translator could not be traced, so it is treated as copyrighted and the app gives this Scripture passage instead.

### cpl-0547 · printed p. 352 (PDF p. 362) · FAITH AND SPIRITUAL GROWTH PRAYERS › 1. Prayer for Seminarians

- **Printed title:** 1. Prayer for Seminarians
- **New title:** Prayer for Seminarians (1 Timothy 4)
- **Printed text was:** Modern prayer for seminarians (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. 1 Timothy 4:12, 15–16, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
Let no man despise thy youth: but be thou an example of the faithful in word, in conversation, in charity, in faith, in chastity. Meditate upon these things, be wholly in these things: that thy profiting may be manifest to all. Take heed to thyself and to doctrine: be earnest in them. For in doing this thou shalt both save thyself and them that hear thee.
```

**New note (“About this prayer”):** St Paul’s advice to the young Timothy: be an example to the faithful, give yourself wholly to these things, and so save yourself and those who hear you. The book prints a modern prayer whose author or translator could not be traced, so it is treated as copyrighted and the app gives this Scripture passage instead.

### cpl-0548 · printed p. 353 (PDF p. 363) · FAITH AND SPIRITUAL GROWTH PRAYERS › 1. Prayer for Seminarians

- **Printed title:** A Seminarian’s Prayer by St. John Henry Newman
- **Printed text was:** The prayer “Radiating Christ” (“Dear Jesus, help me to spread Thy fragrance…”), printed as Newman’s; only its second half is adapted from Newman, and the author of the first part could not be traced (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. St John Henry Newman, Meditations and Devotions (1893), Part III, VII “Jesus the Light of the Soul”, section 3, public domain (dashes in the 1893 text given as commas).
- **Credit line in the app:** St John Henry Newman, Meditations and Devotions (1893), public domain

```text
Stay with me, and then I shall begin to shine as Thou shinest: so to shine as to be a light to others. The light, O Jesus, will be all from Thee. None of it will be mine. No merit to me. It will be Thou who shinest through me upon others. O let me thus praise Thee, in the way which Thou dost love best, by shining on all those around me. Give light to them as well as to me; light them with me, through me. Teach me to show forth Thy praise, Thy truth, Thy will. Make me preach Thee without preaching, not by words, but by my example and by the catching force, the sympathetic influence, of what I do, by my visible resemblance to Thy saints, and the evident fulness of the love which my heart bears to Thee. Amen.
```

**New note (“About this prayer”):** Written by St John Henry Newman (1801–1890), Cardinal and Doctor of the Church, in his meditation “Jesus the Light of the Soul”: a prayer that Christ may shine through the one who prays, so that he preaches without preaching, by example. The book prints the later prayer “Radiating Christ”, which is often credited to Newman but only partly comes from him, and whose first part could not be traced, so the app gives Newman’s own words.

### cpl-0551 · printed p. 355 (PDF p. 365) · FAITH AND SPIRITUAL GROWTH PRAYERS › Prayer for Religious Sisters and Brothers

- **Printed title:** Prayer for the Renewal of Religious Life
- **New title:** Renewal of Religious Life (Ephesians 4 and Psalm 50)
- **Printed text was:** Modern circulating prayer for the renewal of religious life (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Ephesians 4:23–24 and Psalm 50:12 (Douay numbering), Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
And be renewed in the spirit of your mind: and put on the new man, who according to God is created in justice and holiness of truth. Create a clean heart in me, O God: and renew a right spirit within my bowels.
```

**New note (“About this prayer”):** St Paul’s call to be renewed in spirit and put on the new man, with the psalmist’s prayer for a clean heart. The book prints a modern prayer whose author or translator could not be traced, so it is treated as copyrighted and the app gives this Scripture passage instead.

### cpl-0580 · printed p. 371 (PDF p. 381) · THE CHRISTIAN LIFE PRAYERS › Prayer Before a Journey

- **Printed title:** Prayer to St. Christopher
- **Printed text was:** Modern rhyming verse to St Christopher, no traceable author or date (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Psalm 90:11–12, Douay-Rheims (Challoner), public domain, with the traditional invocation of St Christopher.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
For he hath given his angels charge over thee; to keep thee in all thy ways. In their hands they shall bear thee up: lest thou dash thy foot against a stone. Saint Christopher, pray for us.
```

**New note (“About this prayer”):** St Christopher, the “Christ-bearer”, is the patron of travellers. Psalm 90 promises that God’s angels will guard us on all our ways and bear us up. The book prints a modern rhyming prayer whose author could not be traced, so the app gives this psalm with the traditional invocation instead.

### cpl-0585 · printed p. 374 (PDF p. 384) · THE CHRISTIAN LIFE PRAYERS › Prayer After Returning Home

- **Printed title:** Counsel of St. Francis de Sales
- **New title:** On Coming Home (Psalm 120, Hebrews 13)
- **Printed text was:** Counsel attributed to St Francis de Sales, not traced to his writings (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Psalm 120:8 and Hebrews 13:14, Douay-Rheims (Challoner), public domain.
- **Credit line in the app:** Douay-Rheims Bible (public domain)

```text
May the Lord keep thy going in and thy going out; from henceforth now and for ever. For we have not here a lasting city, but we seek one that is to come.
```

**New note (“About this prayer”):** A blessing for the end of a journey: the Lord keeps our going out and our coming in, and every return reminds us that our lasting home is still to come. The book attributes its text to St Francis de Sales, but it could not be found in his writings, so the app gives these words of Scripture instead.

### cpl-0640 · printed p. 408 (PDF p. 418) · SOCIETY AND THE WORLD PRAYERS › Prayer for Justice

- **Printed title:** Prayer for Social Justice
- **New title:** Prayer for Social Justice (Psalm 71)
- **Printed text was:** 20th-century prayer for social justice (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Psalm 71:12–13, Douay-Rheims (Challoner), public domain; the petition is in the book’s own words.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
For he shall deliver the poor from the mighty: and the needy that had no helper. He shall spare the poor and needy: and he shall save the souls of the poor. Lord Jesus, raise up leaders who will defend the poor, and make us hunger and thirst after justice always. Amen.
```

**New note (“About this prayer”):** Psalm 71 describes the just king who defends the poor and the needy who have no helper. The book prints a prayer here whose author or publisher could not be traced, so it is treated as copyrighted and the app gives this Scripture prayer instead.

### cpl-0641 · printed p. 409 (PDF p. 419) · SOCIETY AND THE WORLD PRAYERS › Prayer for Justice

- **Printed title:** Prayer for Justice (from Catholic Social Teaching resources)
- **New title:** Prayer for Justice (Matthew 25)
- **Printed text was:** Prayer from Catholic Social Teaching resources (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Matthew 25:35, 40, Douay-Rheims (Challoner), public domain; the petition is in the book’s own words.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
I was hungry, and you gave me to eat; I was thirsty, and you gave me to drink; I was a stranger, and you took me in. Amen I say to you, as long as you did it to one of these my least brethren, you did it to me. God of justice, open our eyes to see You in the poor. Amen.
```

**New note (“About this prayer”):** In Matthew 25 Christ says that what we do for the least of His brethren we do for Him. The book prints a prayer here whose author or publisher could not be traced, so it is treated as copyrighted and the app gives this Scripture prayer instead.

### cpl-0643 · printed p. 410 (PDF p. 420) · SOCIETY AND THE WORLD PRAYERS › Prayer for the Poor

- **Printed title:** A Prayer for the Poor
- **New title:** A Prayer for the Poor (Tobit 4)
- **Printed text was:** Modern prayer for the poor (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Tobit 4:7 and Proverbs 19:17, Douay-Rheims (Challoner), public domain; the petition is in the book’s own words.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Give alms out of thy substance, and turn not away thy face from any poor person: for so it shall come to pass that the face of the Lord shall not be turned from thee. He that hath mercy on the poor, lendeth to the Lord: and he will repay him. Heavenly Father, help us to feed the hungry, shelter the homeless and care for the sick, for the sake of Your Son, who for our sakes became poor. Amen.
```

**New note (“About this prayer”):** Tobit teaches his son never to turn his face from the poor, and Proverbs says that mercy to the poor is a loan to the Lord. The book prints a prayer here whose author or publisher could not be traced, so it is treated as copyrighted and the app gives this Scripture prayer instead.

### cpl-0645 · printed p. 411 (PDF p. 421) · SOCIETY AND THE WORLD PRAYERS › Prayer for the Poor

- **Printed title:** Prayer from the World Day of the Poor
- **New title:** Prayer for the World Day of the Poor (Luke 4)
- **Printed text was:** Prayer for the World Day of the Poor (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Luke 4:18, Douay-Rheims (Challoner), public domain; the petition is in the book’s own words.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
The Spirit of the Lord is upon me. Wherefore he hath anointed me to preach the gospel to the poor, he hath sent me to heal the contrite of heart. Loving Father, fill us with that same Spirit, that we may bring good news to the poor and work for the relief of all who are oppressed. Amen.
```

**New note (“About this prayer”):** In the synagogue at Nazareth Jesus read that He was anointed to bring the gospel to the poor. The book prints a prayer here whose author or publisher could not be traced, so it is treated as copyrighted and the app gives this Scripture prayer instead.

### cpl-0648 · printed p. 413 (PDF p. 423) · SOCIETY AND THE WORLD PRAYERS › Prayer for Refugees

- **Printed title:** Prayer in Solidarity with Migrants
- **New title:** Prayer in Solidarity with Migrants (Hebrews 13)
- **Printed text was:** Prayer in solidarity with migrants (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Matthew 25:35 and Hebrews 13:2, Douay-Rheims (Challoner), public domain; the petition is in the book’s own words.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
I was a stranger, and you took me in. And hospitality do not forget; for by this some, being not aware of it, have entertained angels. Lord, may we welcome the immigrant and the refugee as You have taught us, and greet each stranger as a neighbour. Amen.
```

**New note (“About this prayer”):** Christ counts welcome given to a stranger as given to Him, and Hebrews reminds us that some have entertained angels unawares. The book prints a prayer here whose author or publisher could not be traced, so it is treated as copyrighted and the app gives this Scripture prayer instead.

### cpl-0649 · printed p. 413 (PDF p. 423) · SOCIETY AND THE WORLD PRAYERS › Prayer for the Homeless

- **Printed title:** Prayer to End Homelessness
- **New title:** Prayer to End Homelessness (Matthew 8)
- **Printed text was:** Modern prayer to end homelessness (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Matthew 8:20, Douay-Rheims (Challoner), public domain; the petition is in the book’s own words.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
The foxes have holes, and the birds of the air nests: but the son of man hath not where to lay his head. Lord Jesus, You knew what it was to have no home; stir in us a compassion that leads to action, bless all who give shelter, and help us build a world where every person has a place to belong. Amen.
```

**New note (“About this prayer”):** Jesus said that the Son of Man had nowhere to lay His head. The book prints a prayer here whose author or publisher could not be traced, so it is treated as copyrighted and the app gives this Scripture prayer instead.

### cpl-0651 · printed p. 414 (PDF p. 424) · SOCIETY AND THE WORLD PRAYERS › 3. Prayer for the Homeless

- **Printed title:** 3. Prayer for the Homeless
- **New title:** Prayer for the Homeless (Luke 2)
- **Printed text was:** Modern prayer for the homeless (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Luke 2:7, Douay-Rheims (Challoner), public domain; the petition is in the book’s own words.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
And she brought forth her firstborn son, and wrapped him up in swaddling clothes, and laid him in a manger; because there was no room for them in the inn. God of compassion, we hold before You those who are homeless, hungry and cold; comfort them, and bless those who give them shelter, food and friendship. Amen.
```

**New note (“About this prayer”):** Christ was born in a stable because there was no room at the inn. The book prints a prayer here whose author or publisher could not be traced, so it is treated as copyrighted and the app gives this Scripture prayer instead.

### cpl-0656 · printed p. 417 (PDF p. 427) · SOCIETY AND THE WORLD PRAYERS › Prayer for Prisoners

- **Printed title:** Prayer of Pope Pius XII for Prisoners
- **New title:** Prayer for Prisoners (Psalm 68)
- **Printed text was:** Pope Pius XII, prayer for prisoners (English translation untraced) (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Psalm 68:34 and Matthew 25:36, Douay-Rheims (Challoner), public domain; the petition is in the book’s own words.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
For the Lord hath heard the poor: and hath not despised his prisoners. I was in prison, and you came to me. Lord Jesus, who were Yourself condemned though innocent, comfort all who are in prison and the families who mourn their absence, and make the time of trial a time of grace. Amen.
```

**New note (“About this prayer”):** The Psalms say that the Lord does not despise His prisoners, and Christ counts a visit to a prisoner as a visit to Him. The book prints an English excerpt of a prayer of Pope Pius XII whose translation could not be traced, so the app gives this Scripture prayer instead.

### cpl-0657 · printed p. 418 (PDF p. 428) · SOCIETY AND THE WORLD PRAYERS › Prayer for Prisoners

- **Printed title:** Prayer to St. Anthony, Liberator of Prisoners
- **New title:** Prayer to St Anthony for Freedom (Luke 4)
- **Printed text was:** Modern prayer to St Anthony, Liberator of Prisoners (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Luke 4:18 and Galatians 5:1, Douay-Rheims (Challoner), public domain; the petition is in the book’s own words.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
The Spirit of the Lord is upon me… he hath sent me to heal the contrite of heart. Stand fast, and be not held again under the yoke of bondage. Lord, free me from the walls of selfishness and prejudice that hold me captive. Saint Anthony, pray for us. Amen.
```

**New note (“About this prayer”):** Christ came to set captives free, and St Paul tells us to stand fast in the freedom Christ has won. St Anthony of Padua is invoked for those in every kind of captivity. The book prints a prayer here whose author or publisher could not be traced, so it is treated as copyrighted and the app gives this Scripture prayer instead.

### cpl-0669 · printed p. 426 (PDF p. 436) · SOCIETY AND THE WORLD PRAYERS › Prayer for Nurses

- **Printed title:** Prayer to St. Gianna Beretta Molla for Health Care Professionals
- **New title:** Prayer for Health Care Workers, with St Gianna
- **Printed text was:** Modern prayer to St Gianna Beretta Molla (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Matthew 25:36, Douay-Rheims (Challoner), public domain; the petition is in the book’s own words.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
I was sick, and you visited me. Lord, bless all doctors, nurses and health care workers, and those who are themselves sick in body or in spirit; keep their eyes fixed on You, and watch over their families. Saint Gianna Beretta Molla, pray for them and pray for us.
```

**New note (“About this prayer”):** St Gianna Beretta Molla was a doctor, wife and mother; Christ says that whoever visits the sick visits Him. The book prints a prayer here whose author or publisher could not be traced, so it is treated as copyrighted and the app gives this Scripture prayer instead.

### cpl-0672 · printed p. 428 (PDF p. 438) · SOCIETY AND THE WORLD PRAYERS › Prayer for Scientists

- **Printed title:** Johannes Kepler’s Prayer
- **New title:** Prayer of a Scientist (Psalms 18 and 8)
- **Printed text was:** Modern English translation of Johannes Kepler’s Latin (Harmonices Mundi, 1619) (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Psalm 18:2 and Psalm 8:4, Douay-Rheims (Challoner), public domain; the petition is in the book’s own words.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
The heavens shew forth the glory of God, and the firmament declareth the work of his hands. For I will behold thy heavens, the works of thy fingers: the moon and the stars which thou hast founded. Lord, if the beauty of Your works has made me proud, forgive me, and let all my study lead to Your glory. Amen.
```

**New note (“About this prayer”):** The astronomer Johannes Kepler ended one of his great works with a prayer that his study of the heavens might give glory to God, in the spirit of these psalms. The book prints a modern English translation whose translator could not be traced, so the app gives the psalms with a short prayer in the same spirit.

### cpl-0675 · printed p. 430 (PDF p. 440) · SOCIETY AND THE WORLD PRAYERS › Prayer for Teachers

- **Printed title:** Prayer for Educators
- **New title:** Prayer for Educators (Daniel 12)
- **Printed text was:** Modern prayer for Catholic schools (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Daniel 12:3, Douay-Rheims (Challoner), public domain; the petition is in the book’s own words.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
But they that are learned shall shine as the brightness of the firmament: and they that instruct many to justice, as stars for all eternity. Almighty God, bless all who teach in our Catholic schools, and make our schools homes of faith, learning and love. Amen.
```

**New note (“About this prayer”):** Daniel promises that those who instruct many in justice will shine like the stars. The book prints a prayer here whose author or publisher could not be traced, so it is treated as copyrighted and the app gives this Scripture prayer instead.

### cpl-0680 · printed p. 434 (PDF p. 444) · SOCIETY AND THE WORLD PRAYERS › Prayer During War

- **Printed title:** On the Eve of Battle
- **New title:** On the Eve of Battle (Psalm 26)
- **Printed text was:** Prayer on the eve of battle close to modern Missal wording (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Psalm 26:1, 3, Douay-Rheims (Challoner), public domain; the petition is in the book’s own words.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
The Lord is my light and my salvation, whom shall I fear? The Lord is the protector of my life: of whom shall I be afraid? If armies in camp should stand together against me, my heart shall not fear. Saint Michael the Archangel, defend us in battle. Amen.
```

**New note (“About this prayer”):** Psalm 26 is the prayer of one who trusts God even when armies stand against him; St Michael is invoked as the protector of all who fight against evil. The book prints a prayer here whose author or publisher could not be traced, so it is treated as copyrighted and the app gives this Scripture prayer instead.

### cpl-0682 · printed p. 435 (PDF p. 445) · SOCIETY AND THE WORLD PRAYERS › Prayer During Economic Hardship

- **Printed title:** Prayer to St. Joseph for the Unemployed
- **New title:** Prayer to St Joseph for the Unemployed (Matthew 6)
- **Printed text was:** Modern prayer to St Joseph for the unemployed (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Matthew 6:31–33, Douay-Rheims (Challoner), public domain; the petition is in the book’s own words.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Be not solicitous therefore, saying, What shall we eat: or what shall we drink, or wherewith shall we be clothed? For your Father knoweth that you have need of all these things. Seek ye therefore first the kingdom of God, and his justice, and all these things shall be added unto you. Saint Joseph, patron of workers, pray for all who are out of work, and obtain for them a just and honourable livelihood. Amen.
```

**New note (“About this prayer”):** Christ promises that the Father knows what we need. St Joseph, who worked to provide for the Holy Family, is the patron of workers. The book prints a prayer here whose author or publisher could not be traced, so it is treated as copyrighted and the app gives this Scripture prayer instead.

### cpl-0683 · printed p. 435 (PDF p. 445) · SOCIETY AND THE WORLD PRAYERS › Prayer During Economic Hardship

- **Printed title:** Prayer to St. Joseph for Job Security
- **New title:** Prayer to St Joseph for Job Security (Psalm 36)
- **Printed text was:** Modern prayer to St Joseph for job security (owner untraced, so treated as copyrighted)
- **Replacement:** Traditional public-domain wording. Psalm 36:3, 5, Douay-Rheims (Challoner), public domain; the petition is in the book’s own words.
- **Credit line in the app:** Douay-Rheims Bible (public domain) and the book’s own words

```text
Trust in the Lord, and do good, and dwell in the land, and thou shalt be fed with its riches. Commit thy way to the Lord, and trust in him, and he will do it. Saint Joseph, guardian of the Redeemer, protect my work, and may daily bread never be lacking in my home. Amen.
```

**New note (“About this prayer”):** Psalm 36 asks us to commit our way to the Lord and trust in Him. St Joseph is the patron of workers. The book prints a prayer here whose author or publisher could not be traced, so it is treated as copyrighted and the app gives this Scripture prayer instead.


## Extraction and label fixes (no copyright issue) (3)

### cpl-0242 · printed p. 195 (PDF p. 205) · FORGIVENESS AND MERCY PRAYERS › FORGIVENESS AND MERCY PRAYERS

- **Printed title:** Psalm 51 (the Miserere), traditionally attributed to King
- **New title:** Prayer for Sincere Repentance
- **Printed text was:** (no change of wording; title and text were garbled by extraction)
- **Replacement:** Extraction/label fix only (wording unchanged). The book’s own text, unchanged; the commentary on Psalm 51 that had been merged into it now sits with the psalm (cpl-0241).
- **Credit line in the app:** Catholic Prayers: A Prayer for Every Need

```text
O Lord, show Your mercy to me and gladden my heart. I am like the man on the way to Jericho who was overtaken by robbers, wounded and left for dead. O Good Samaritan, come to my aid. I am like the sheep that went astray. O Good Shepherd, seek me out and bring me home according to Your will. Let me dwell in Your house all the days of my life and praise You for ever and ever. Amen.
```

**New note (“About this prayer”):** A prayer of repentance built on Christ’s own images of mercy: the Good Samaritan who stops for the wounded traveller (Luke 10:30–35) and the Good Shepherd who seeks the lost sheep (Luke 15:4–7).

### cpl-0566 · printed p. 363 (PDF p. 373) · THE CHRISTIAN LIFE PRAYERS › Morning Prayer

- **Printed title:** Benedict (c. 480–547), it places the entire day under
- **New title:** Benedictus (Canticle of Zechariah)
- **Printed text was:** (no change of wording; title and text were garbled by extraction)
- **Replacement:** Extraction/label fix only (wording unchanged). ELLC 1988 Benedictus (unchanged wording); a stray commentary line and heading were removed from the text.
- **Credit line in the app:** English translation of the Benedictus © ELLC 1988 (used freely with acknowledgement)

```text
Blessed be the Lord, the God of Israel; he has come to his people and set them free… In the tender compassion of our God the dawn from on high shall break upon us, to shine on those who dwell in darkness and the shadow of death, and to guide our feet into the way of peace.
```

### cpl-0576 · printed p. 369 (PDF p. 379) · THE CHRISTIAN LIFE PRAYERS › Prayer Before Sleep

- **Printed title:** Prayer Before Sleep
- **New title:** Intention Before Sleep (taught to St. Gertrude)
- **Printed text was:** (no change of wording; title and text were garbled by extraction)
- **Replacement:** Extraction/label fix only (wording unchanged). The book’s own text, unchanged; a stray commentary sentence and heading were removed from the text.
- **Credit line in the app:** Catholic Prayers: A Prayer for Every Need

```text
O Lord Jesus, I accept this sleep in the love with which Thou didst sanctify it when Thou didst deign to sleep in Thy most sacred Humanity, to the glory of God the Father, and for the salvation of all the whole human race; beseeching Thee that, in union with Thy Divine Love, it may tend to the increase in grace and glory of all Thine elect… Amen.
```


## Notes corrected without changing the prayer

- cpl-0500 (Prayer of St. Augustine): only the first sentence is St Augustine’s (Confessions I, 1); the petition after it is not his. New note: “The first sentence is from the opening of St Augustine’s Confessions (Book I, 1): “You have made us for Yourself, and our heart is restless until it rests in You.” The petition that follows is not Augustine’s own words but a prayer in the same spirit. The great Doctor of the Church expresses the fundamental truth that the human heart is made for God and can find lasting peace only in loving Him.”
- cpl-0117 (Prayer in Time of Abandonment): title and note now say St. John Henry Newman (canonised 13 Oct 2019), not Bl.; the notes of cpl-0194 and cpl-0386 likewise.
- cpl-0316 (Prayer in Time of Natural Disaster): the note said it draws on the Roman Ritual; it is the book’s own prayer. New note: “Written for this book in the spirit of the Church’s prayers in time of calamity. It acknowledges God’s sovereignty over creation while pleading for protection and trust, echoing the confidence of Psalm 46 that God remains our refuge even when the mountains shake and the waters rage.”
- cpl-0559 (Prayer for Catechumens and Candidates): the note implied it is from the Rite of Christian Initiation; it is the book’s own prayer. New note: “Written for this book, rooted in 1 Timothy 2:4 and the Church’s ancient prayers for catechumens. It asks God to guide those preparing for Baptism or full communion (through the Order of Christian Initiation of Adults) toward the fullness of Catholic faith and the sacraments.”


## App-only changes (not in the book)

The app’s own small library (lib/data/prayer_library.dart) also used copyrighted wording, now replaced: Psalm 23 (King James Version) and the Magnificat, Benedictus and Nunc Dimittis (Book of Common Prayer 1662 wording; Crown rights in the UK) now follow the Douay-Rheims Bible, the Te Deum is our own translation from the Latin, the Suscipe (Fr Puhl’s 1951 wording) our own translation from the Spanish and the Canticle of the Sun our own translation from the Umbrian; the Nicene Creed (traditional public-domain text, as cpl-0015), Compline (our translation of “In manus tuas” and “Salva nos”), the Confiteor (our translation of the Latin of the Order of Mass, replacing ICEL 2010), Psalm 4 (Douay-Rheims, replacing NRSV) and the Divine Mercy Chaplet (our translation from St Faustina’s Polish, replacing the Marian Fathers’ wording).


## Credit lines for the book’s copyright page

- English translation of the Benedictus, Magnificat and Nunc dimittis © 1988 English Language Liturgical Consultation (ELLC), used freely with acknowledgement (englishtexts.org).
- Scripture quotations marked Douay-Rheims are from the Douay-Rheims Bible, Challoner revision, which is in the public domain.
- Translations from the Latin, Polish, Spanish and Umbrian originals marked as ours © Modern Life Press.
- Splendor Paternae Gloriae tr. Robert Bridges (1899); Veni Sancte Spiritus tr. Edward Caswall (1849); “All creatures of our God and King”, William H. Draper (1919): public domain.
- The second pass (part C) switched every Scripture quotation I could identify in RSV, ESV, NABRE, a modern psalter or the King James Version to the Douay-Rheims. Short Gospel phrases used as ordinary prayer language (for example “Not my will but Yours be done”) and the ELLC canticles were left as they are.
