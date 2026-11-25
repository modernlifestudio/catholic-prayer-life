# Prayer Life 1.2.0: automated check of the fresh translations (25 Nov 2026)

Tom chose (13:38 GMT) an automated check, not a human one. For each text: find a published original online, compare word for word, back-translate independently, check fidelity. Done 13:20–14:00 GMT, Europe/London. Branch release/1.2. Not built or submitted.

**Checked:** 57 fresh translations in the book list (OURS), plus 6 library texts (Compline, Confiteor, Te Deum, Canticle of the Sun, Suscipe, Chaplet) and the original-language wordings used in the es/fr/pt/it versions (Foucauld fr, Thérèse fr, Nada te turbe es, Suscipe es, Cantico it). 5 attributions retraced (0496, 0500, 0521, 0531, 0548).

**Convention, not counted as an error:** where the Latin has the long conclusion “Per Dominum nostrum…”, some texts use the short ending “Through Christ our Lord. Amen.” (devotional convention; noted in the md caveats).

## Fixes (English in the app and the md; es/fr/pt/it re-translated in batch_25a.py)

| id | Original checked against | Error | Fix |
|---|---|---|---|
| cpl-0605 | Missale Romanum 2002, 1 Jan collect (catholiccrossreference.online) | “that we may know the help of her intercession” loosened “ut ipsam pro nobis intercedere sentiamus” | “that we may experience her interceding for us” |
| cpl-0728 | MR 2002, All Souls, Mass 1 collect | “our hope may wait more firmly for the resurrection” missed “in famulorum tuorum praestolata resurrectione spes quoque nostra firmetur” | “as our faith … is deepened, our hope too may be made firm in the awaited resurrection of Your servants” |
| cpl-0139 | Rituale Romanum, “Respice, Domine, famulum tuum” | subject of the clause is the soul (“emendata … se sentiat … salvatam”), not the sick person; “soon” for “continuo” | “so that, amended by chastisements, it may at once feel itself saved by Your healing” (his/her forms removed) |
| cpl-0181 | Catechism 1020, Latin (vatican.va) | added “Through Christ our Lord”; omitted “apud Deum” | ending removed; “your dwelling with God in holy Zion” |
| cpl-0515 | Prayer of St Ambrose, “accedere vereor et contremisco” (prayinglatin.com) | “approach with fear and trembling” reversed the sense | “fear and tremble to approach” |
| cpl-0692 | Leo the Great, Sermon 21.3 (dhspriory.org Kenny) | “Amen” added to a sermon | removed |
| cpl-0509 | Dzienniczek 163 (zgromadzeniemilosierdziabozego.pl, kjb24.pl, modlitwa.net) | ears and tongue sections omitted without a mark | “…” inserted between eyes and hands |
| cpl-0033, 0092 | Foucauld, “Mon Père, je m’abandonne à toi” (eglise.catholique.fr, cathedrale-nantes.fr) | opening “Father, I abandon myself into your hands” | “My Father, I abandon myself to you”; Spanish version also fixed (“amarte es darme” → “es una necesidad de amor darme”) |
| cpl-0050 | Thérèse, Ms C 3r° (carmel.asso.fr) | passage (Prov 9:4, Is 66:12-13) omitted without a mark | “…” inserted after “perfection.” |
| cpl-0175 | Rituale Romanum; usuarium (post-communion pro infirmis) | “mereatur” omitted; basis wrongly called it the votive-Mass collect | “may be found worthy to be restored…”; basis: Ordo ad visitandum infirmos, and the post-communion (plural) of the Mass for the sick |
| cpl-0133 | Slavonic prayer book, 5th prayer before sleep (pravmolitva.ru, tihvin-hram.ru) | the Greek incipit cited could not be found in any Greek source; the text matches the Slavonic | wording correct; source/basis/note changed to “translation of the prayer as printed in the Church Slavonic prayer book” |
| cpl-0548 | Newman, Meditations and Devotions III.VII.3 (1893); fauxtations (Fr Horton) | printed “Radiating Christ” (“help me to spread Thy fragrance…”) is only half Newman; first half untraced | replaced (Tom’s untraced-owner rule) with Newman’s own 1893 text, public domain |
| cpl-0500 | Confessions I.1 | note said the whole prayer is from the Confessions | note corrected: first sentence only |
| cpl-0117 (+0194, 0386 notes) | — | “Bl.” Newman | “St.” (canonised 13 Oct 2019) |
| cpl-0017, 0250 | — | — | md entries now say “For the book: drop the ICEL form, print the traditional Act of Contrition” |
| Library Confiteor | Ordo Missae 2002 | “Amen” added | removed |
| Library Te Deum, Canticle | Te Deum; Cantico (treccani, liberliber) | excerpts not marked | attribution says “(excerpt)” |

## Verified, no change

0002/0361 Trisagion; 0023/0084 Nada te turbe (es.wikisource, intratext); 0036/0093/0473 Suscipe (Ejercicios 234); 0078 Clement XI; 0123, 0715 Easter; 0135/0297/0574 Compline (Cantus DB, latinitasapp); 0214 Benedic domum; 0258/0259/0363 Dz. 476; 0325 Exaudi nos; 0362; 0365/0366/0676 Cantico (treccani, liberliber); 0376 John of the Cross to Juana de Pedraza; 0424; 0517/0530 Aquinas; 0543; 0553 (clerus.org 1962 Missal no. 1806); 0604; 0627 Subvenite (gregorien.info); 0637; 0639 Sub tuum; 0642; 0668; 0679; 0688; 0691; 0697; 0703; 0706; 0709; 0712 (Liturgia Horarum, Holy Saturday Lauds); 0718; 0721; 0724; library Compline, Canticle, Suscipe, Chaplet.

## Attributions retraced

- 0496 Aquinas “Concede mihi, misericors Deus”: genuine (Piae preces; corpusthomisticum). Kept.
- 0500 Augustine: first sentence Confessions I.1; rest not his. Note corrected.
- 0521 Alphonsus: Visits to the Blessed Sacrament, act before each visit (Coffin translation 1855, PD); book text is a modernised excerpt. Kept.
- 0531 Bonaventure “Transfige”: traditional attribution; core from his Soliloquium (preces-latinae.org). Note already says “Attributed”. Kept.
- 0548 Newman “Radiating Christ”: only half Newman. Replaced (above).

## Could not verify

- No Greek original found for cpl-0133 (now sourced to the Slavonic).
- The Trisagion wording follows the book (not a translation question).
- No printed (paper) edition was consulted; all sources are online.
