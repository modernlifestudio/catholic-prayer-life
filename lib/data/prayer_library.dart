import '../models/need.dart';
import '../models/prayer.dart';
import '../models/section.dart';

class PrayerLibrary {
  const PrayerLibrary._();

  static const Prayer signOfTheCross = Prayer(
    title: 'The Sign of the Cross',
    attribution: 'Traditional',
    category: 'Daily Prayers',
    paragraphs: <String>[
      'In the name of the Father, and of the Son, and of the Holy Spirit. '
          'Amen.',
    ],
    aboutText:
        'The prayer every other prayer begins and ends with, traced '
        'on the body since the earliest centuries of the Church.',
  );

  static const Prayer ourFather = Prayer(
    title: 'The Our Father',
    attribution: 'The words of Christ, Matthew 6',
    category: 'Daily Prayers',
    paragraphs: <String>[
      'Our Father, who art in heaven, hallowed be thy name; thy kingdom '
          'come; thy will be done on earth as it is in heaven.',
      'Give us this day our daily bread; and forgive us our trespasses as we '
          'forgive those who trespass against us; and lead us not into '
          'temptation, but deliver us from evil. Amen.',
    ],
    aboutText:
        'The only prayer Christ himself taught, given when the '
        'disciples asked him how to pray.',
  );

  static const Prayer hailMary = Prayer(
    title: 'The Hail Mary',
    attribution: 'Traditional',
    category: 'Daily Prayers',
    paragraphs: <String>[
      'Hail Mary, full of grace, the Lord is with thee. Blessed art thou '
          'among women, and blessed is the fruit of thy womb, Jesus.',
      'Holy Mary, Mother of God, pray for us sinners, now and at the hour of '
          'our death. Amen.',
    ],
    aboutText:
        "The angel's greeting and Elizabeth's, joined to a petition "
        'the Church added later. The prayer of the rosary.',
  );

  static const Prayer gloryBe = Prayer(
    title: 'The Glory Be',
    attribution: 'Traditional',
    category: 'Daily Prayers',
    paragraphs: <String>[
      'Glory be to the Father, and to the Son, and to the Holy Spirit:',
      'as it was in the beginning, is now, and ever shall be, world without '
          'end. Amen.',
    ],
    aboutText:
        'The doxology that closes the psalms and the hours. Short '
        'enough to say anywhere, and old enough to have been said everywhere.',
  );

  static const Prayer apostlesCreed = Prayer(
    title: "The Apostles' Creed",
    attribution: 'Traditional',
    category: 'The Creeds',
    paragraphs: <String>[
      'I believe in God, the Father almighty, Creator of heaven and earth, '
          'and in Jesus Christ, his only Son, our Lord, who was conceived by '
          'the Holy Spirit, born of the Virgin Mary, suffered under Pontius '
          'Pilate, was crucified, died and was buried; he descended into '
          'hell; on the third day he rose again from the dead; he ascended '
          'into heaven, and is seated at the right hand of God the Father '
          'almighty; from there he will come to judge the living and the '
          'dead.',
      'I believe in the Holy Spirit, the holy catholic Church, the communion '
          'of saints, the forgiveness of sins, the resurrection of the body, '
          'and life everlasting. Amen.',
    ],
    aboutText:
        'The baptismal creed of the Roman Church, and the creed of '
        'the rosary. The shorter of the two the Church says.',
  );

  static const Prayer niceneCreed = Prayer(
    title: 'The Nicene Creed',
    attribution: 'The Councils of Nicaea and Constantinople, 325 and 381',
    category: 'The Creeds',
    paragraphs: <String>[
      'I believe in one God, the Father almighty, maker of heaven and earth, '
          'of all things visible and invisible.',
      'I believe in one Lord Jesus Christ, the Only Begotten Son of God, born '
          'of the Father before all ages: God from God, Light from Light, '
          'true God from true God, begotten, not made, consubstantial with '
          'the Father; through him all things were made. For us men and for '
          'our salvation he came down from heaven, and was incarnate of the '
          'Holy Spirit and the Virgin Mary, and became man.',
      'For our sake he was crucified under Pontius Pilate, he suffered death '
          'and was buried, and rose again on the third day in accordance with '
          'the Scriptures. He ascended into heaven and is seated at the right '
          'hand of the Father. He will come again in glory to judge the '
          'living and the dead, and his kingdom will have no end.',
      'I believe in the Holy Spirit, the Lord, the giver of life, who '
          'proceeds from the Father and the Son, who with the Father and the '
          'Son is adored and glorified, who has spoken through the prophets.',
      'I believe in one, holy, catholic and apostolic Church. I confess one '
          'Baptism for the forgiveness of sins and I look forward to the '
          'resurrection of the dead and the life of the world to come. Amen.',
    ],
    aboutText:
        'Hammered out at two councils against the Arian crisis, and '
        'said at Mass on Sundays ever since.',
  );

  static const Prayer guardianAngel = Prayer(
    title: 'Angel of God',
    attribution: 'Traditional',
    category: 'Morning & Night',
    paragraphs: <String>[
      'Angel of God, my guardian dear, to whom God’s love commits me '
          'here, ever this day be at my side, to light and guard, to rule and '
          'guide. Amen.',
    ],
    aboutText:
        'A child learns this one first and often keeps it longest. '
        'Said on waking, or at any threshold.',
  );

  static const Prayer morningOffering = Prayer(
    title: 'Morning Offering to the Sacred Heart',
    attribution: 'Apostleship of Prayer, 1844',
    category: 'Morning & Night',
    paragraphs: <String>[
      'O Jesus, through the Immaculate Heart of Mary, I offer you my '
          'prayers, works, joys and sufferings of this day, in union with the '
          'holy sacrifice of the Mass throughout the world.',
      'I offer them for all the intentions of your Sacred Heart: the '
          'salvation of souls, reparation for sin, and the reunion of all '
          'Christians. Amen.',
    ],
    aboutText:
        'Hands the whole day over before it starts, so that ordinary '
        'work is prayed rather than merely done.',
  );

  static const Prayer actOfContritionShort = Prayer(
    title: 'Act of Contrition',
    attribution: 'Traditional',
    category: 'Morning & Night',
    paragraphs: <String>[
      'O my God, I am heartily sorry for having offended thee, and I detest '
          'all my sins because of thy just punishments, but most of all '
          'because they offend thee, my God, who art all good and deserving '
          'of all my love.',
      'I firmly resolve, with the help of thy grace, to sin no more and to '
          'avoid the near occasions of sin. Amen.',
    ],
    aboutText:
        'Said in confession, and again at the end of the day before '
        'sleep.',
  );

  static const Prayer graceBeforeMeals = Prayer(
    title: 'Grace Before Meals',
    attribution: 'Traditional',
    category: 'At Table',
    paragraphs: <String>[
      'Bless us, O Lord, and these thy gifts, which we are about to receive '
          'from thy bounty, through Christ our Lord. Amen.',
    ],
    aboutText: 'The oldest habit of the Christian table, and the shortest.',
  );

  static const Prayer graceAfterMeals = Prayer(
    title: 'Grace After Meals',
    attribution: 'Traditional',
    category: 'At Table',
    paragraphs: <String>[
      'We give thee thanks, almighty God, for all thy benefits, who livest '
          'and reignest, world without end. Amen.',
      'May the souls of the faithful departed, through the mercy of God, '
          'rest in peace. Amen.',
    ],
    aboutText:
        'Thanks at the end of the meal, with a word for the dead who '
        'once sat at the same table.',
  );

  static const Prayer angelus = Prayer(
    title: 'The Angelus',
    attribution: 'Traditional',
    category: 'Morning & Night',
    paragraphs: <String>[
      'The angel of the Lord declared unto Mary. And she conceived of the '
          'Holy Spirit. Hail Mary…',
      'Behold the handmaid of the Lord. Be it done unto me according to thy '
          'word. Hail Mary…',
      'And the Word was made flesh. And dwelt among us. Hail Mary…',
      'Pour forth, we beseech thee, O Lord, thy grace into our hearts, that '
          'we to whom the Incarnation of Christ thy Son was made known by the '
          'message of an angel, may by his Passion and Cross be brought to '
          'the glory of his Resurrection. Through the same Christ our Lord. '
          'Amen.',
    ],
    aboutText:
        'Said at six, at noon and at six, when the bell rang for it. '
        'Replaced by the Regina Caeli through Eastertide.',
  );

  static const Section sectionI = Section(
    numeral: 'I',
    name: 'Essential Prayers',
    subtitle: "Our Father · Hail Mary · The Apostles' Creed",
    needs: <Need>[
      Need(
        name: 'Daily Prayers',
        description: 'The ones every Catholic knows by heart',
        prayers: <Prayer>[signOfTheCross, ourFather, hailMary, gloryBe],
      ),
      Need(
        name: 'The Creeds',
        description: 'What the Church believes, said aloud',
        prayers: <Prayer>[apostlesCreed, niceneCreed],
      ),
      Need(
        name: 'Morning & Night',
        description: 'Opening the day, and closing it',
        prayers: <Prayer>[
          guardianAngel,
          morningOffering,
          angelus,
          actOfContritionShort,
        ],
      ),
      Need(
        name: 'At Table',
        description: 'Before the meal, and after it',
        prayers: <Prayer>[graceBeforeMeals, graceAfterMeals],
      ),
    ],
  );

  static const Prayer suscipe = Prayer(
    title: 'Suscipe',
    attribution: 'St. Ignatius of Loyola, 1491–1556',
    category: 'Perseverance',
    paragraphs: <String>[
      'Take, Lord, and receive all my liberty, my memory, my understanding, '
          'and my entire will — all that I have and possess.',
      'Thou hast given all to me. To thee, O Lord, I return it. All is thine; '
          'dispose of it wholly according to thy will. Give me thy love and '
          'thy grace, for this is enough for me.',
    ],
    aboutText:
        'The prayer that closes the Spiritual Exercises. Everything '
        'handed back, and only two things asked for.',
  );

  static const Prayer prayerForPerseverance = Prayer(
    title: 'For Perseverance',
    attribution: 'Traditional',
    category: 'Perseverance',
    paragraphs: <String>[
      'O Lord Jesus Christ, who hast said, ask and it shall be given you, '
          'seek and you shall find, knock and it shall be opened to you: '
          'grant, we beseech thee, to us who ask, the gift of thy divine '
          'love.',
      'Grant that we may love thee with our whole heart, in word and in '
          'work, and never cease from showing forth thy praise. Amen.',
    ],
    aboutText:
        'For the long stretch rather than the crisis — the grace to '
        'keep going when nothing has changed.',
  );

  static const Prayer toStMonica = Prayer(
    title: 'To St. Monica',
    attribution: 'Traditional',
    category: 'Long Waiting',
    paragraphs: <String>[
      'Blessed Monica, mother of Augustine, you wept and prayed for your son '
          'through years that gave you no sign of an answer.',
      'Obtain for me the patience that outlasts discouragement, and the trust '
          'that God is at work where I cannot see him. Pray for those I carry '
          'and cannot help, as you carried your son. Amen.',
    ],
    aboutText:
        'Monica prayed for Augustine for seventeen years before his '
        'conversion. The patron of those whose prayers are not yet answered.',
  );

  static const Prayer psalmTwentyThree = Prayer(
    title: 'Psalm 23',
    attribution: 'The Psalter',
    category: 'Long Waiting',
    paragraphs: <String>[
      'The Lord is my shepherd; I shall not want. He maketh me to lie down in '
          'green pastures; he leadeth me beside the still waters. He restoreth '
          'my soul.',
      'Yea, though I walk through the valley of the shadow of death, I will '
          'fear no evil, for thou art with me; thy rod and thy staff, they '
          'comfort me.',
      'Surely goodness and mercy shall follow me all the days of my life, and '
          'I will dwell in the house of the Lord for ever.',
    ],
    aboutText:
        'The psalm said at sickbeds and gravesides, and by anyone '
        'walking through a dark stretch of their own.',
  );

  static const Prayer prayerInTemptation = Prayer(
    title: 'In Temptation',
    attribution: 'Traditional',
    category: 'Under Trial',
    paragraphs: <String>[
      'O God, my strength, come quickly to help me. Do not let me be overcome '
          'by what I cannot carry alone.',
      'Set your Cross before my eyes, and hold me until this passes. Amen.',
    ],
    aboutText:
        'Short on purpose. A prayer for the moment itself, not for '
        'afterwards.',
  );

  static const Section sectionII = Section(
    numeral: 'II',
    name: 'Strength & Endurance',
    subtitle: 'Suscipe · To St. Monica · Psalm 23',
    needs: <Need>[
      Need(
        name: 'Perseverance',
        description: 'Keeping on when nothing has changed',
        prayers: <Prayer>[suscipe, prayerForPerseverance],
      ),
      Need(
        name: 'Long Waiting',
        description: 'Years of praying without an answer',
        prayers: <Prayer>[toStMonica, psalmTwentyThree],
      ),
      Need(
        name: 'Under Trial',
        description: 'The hour it is hardest to hold on',
        prayers: <Prayer>[prayerInTemptation],
      ),
    ],
  );

  static const Prayer letNothingDisturbYou = Prayer(
    title: 'Let Nothing Disturb You',
    attribution: 'St. Teresa of Ávila',
    category: 'Anxiety',
    paragraphs: <String>[
      'Let nothing disturb you,',
      'let nothing frighten you.',
      'All things pass away;',
      'God never changes.',
      'Patience obtains all things.',
      'Whoever has God lacks nothing;',
      'God alone suffices.',
    ],
    aboutText:
        'Found written in her breviary after her death, and known '
        'since as her bookmark. Each line stands on its own.',
  );

  static const Prayer doNotLookForwardInFear = Prayer(
    title: 'Do Not Look Forward in Fear',
    attribution: 'St. Francis de Sales, 1567–1622',
    category: 'Anxiety',
    paragraphs: <String>[
      'Do not look forward in fear to the changes of life; rather, look to '
          'them with full hope that as they arise, God, whose very own you '
          'are, will lead you safely through all things; and when you cannot '
          'stand it, God will carry you in His arms.',
      'Do not fear what may happen tomorrow; the same everlasting Father '
          'who cares for you today will take care of you then and every '
          'day. He will either shield you from suffering or will give you '
          'unfailing strength to bear it.',
      'Be at peace, and put aside all anxious thoughts and imaginations.',
    ],
    aboutText:
        'From a letter of spiritual direction by St. Francis de '
        'Sales, Bishop of Geneva and patron of the anxious. Often prayed '
        'slowly, one sentence at a time.',
  );

  static const Prayer toStDymphna = Prayer(
    title: 'Prayer to St. Dymphna',
    attribution: 'Traditional',
    category: 'Anxiety',
    paragraphs: <String>[
      'Good St. Dymphna, great wonder-worker in every affliction of mind '
          'and heart, I come to you for help.',
      'Keep me in the shelter of your prayers, and quiet the fears that '
          'will not leave me.',
    ],
    aboutText:
        'Patron of those who suffer nervous and mental afflictions, '
        'venerated at Geel since the thirteenth century.',
  );

  static const Prayer outOfTheDepths = Prayer(
    title: 'Out of the Depths (Psalm 130)',
    attribution: 'The Psalter',
    category: 'Low Days',
    paragraphs: <String>[
      'Out of the depths I have cried to thee, O Lord: Lord, hear my voice.',
      'Let thine ears be attentive to the voice of my supplication. If thou, '
          'O Lord, wilt mark iniquities: Lord, who shall stand it?',
      'My soul hath relied on his word: my soul hath hoped in the Lord. From '
          'the morning watch even until night, let Israel hope in the Lord.',
    ],
    aboutText:
        'The De Profundis. Said when there is nothing to report but '
        'the depth itself.',
  );

  static const Prayer forAHeavyMind = Prayer(
    title: 'For a Heavy Mind',
    attribution: 'Composed for this collection',
    category: 'Low Days',
    paragraphs: <String>[
      'Lord, I cannot lift this on my own, and I have stopped pretending '
          'otherwise.',
      'Carry what I cannot. Let me do the next small thing, and no more than '
          'that. Amen.',
    ],
    aboutText:
        'Not a traditional text. Written for the days when the '
        'ordinary prayers are too long to say.',
  );

  static const Prayer nowILayMe = Prayer(
    title: 'Now I Lay Me Down to Sleep',
    attribution: 'Traditional',
    category: 'Sleeplessness',
    paragraphs: <String>[
      'Now I lay me down to sleep, I pray the Lord my soul to keep.',
      'May angels watch me through the night, and wake me with the morning '
          'light.',
    ],
    aboutText:
        "A child's prayer before sleep, said at the bedside. In print "
        'since the eighteenth century.',
  );

  static const Prayer compline = Prayer(
    title: 'Compline',
    attribution: 'Liturgy of the Hours',
    category: 'Sleeplessness',
    paragraphs: <String>[
      'Into your hands, O Lord, I commend my spirit.',
      'Protect us, Lord, as we stay awake; watch over us as we sleep, that '
          'awake we may keep watch with Christ, and asleep, rest in his peace.',
    ],
    aboutText:
        "The Church's prayer at day's end, when sleep will not come. "
        'The last of the hours, prayed before rest.',
  );

  static const Prayer psalmFour = Prayer(
    title: 'Psalm 4',
    attribution: 'The Psalter',
    category: 'Sleeplessness',
    paragraphs: <String>[
      'Answer me when I call, O God of my right; you gave me room when I was '
          'in distress.',
      'In peace I will lie down and sleep, for you alone, O Lord, make me lie '
          'down in safety.',
    ],
    aboutText:
        'The night psalm of Compline, prayed at the close of the day '
        'since the earliest monastic hours.',
  );

  static const Prayer nightExamen = Prayer(
    title: 'Night Examen',
    attribution: 'St. Ignatius of Loyola',
    category: 'Peace of Mind',
    paragraphs: <String>[
      'Give thanks for the light of this day, whatever it held.',
      'Ask where God was near, and where you turned away. Then close the day '
          'in peace, and let tomorrow wait.',
    ],
    aboutText:
        'Closing the day in peace when sleep is far off. A short form '
        'of the Ignatian examination of conscience.',
  );

  static const Prayer intoYourHands = Prayer(
    title: 'Into Your Hands, O Lord',
    attribution: 'Traditional',
    category: 'Peace of Mind',
    paragraphs: <String>[
      'Into your hands, O Lord, I commend the worries of this day.',
      'What I cannot mend tonight, I leave with you until morning.',
    ],
    aboutText:
        "Handing over the night's worries before sleep, in the words "
        'of Christ on the cross.',
  );

  static const Section sectionIII = Section(
    numeral: 'III',
    name: 'Mental & Emotional Wellbeing',
    subtitle: 'Prayer to St. Dymphna · Let Nothing Disturb You',
    needs: <Need>[
      Need(
        name: 'Anxiety',
        description: 'A mind that races, and will not settle',
        prayers: <Prayer>[
          letNothingDisturbYou,
          doNotLookForwardInFear,
          toStDymphna,
        ],
      ),
      Need(
        name: 'Low Days',
        description: 'When the weight will not lift',
        prayers: <Prayer>[outOfTheDepths, forAHeavyMind],
      ),
      Need(
        name: 'Sleeplessness',
        description: 'The small hours, still awake',
        prayers: <Prayer>[nowILayMe, compline, psalmFour],
      ),
      Need(
        name: 'Peace of Mind',
        description: 'Setting the day down before sleep',
        prayers: <Prayer>[nightExamen, intoYourHands],
      ),
    ],
  );

  static const Prayer toStRaphael = Prayer(
    title: 'Prayer to St. Raphael',
    attribution: 'Traditional',
    category: 'Illness',
    paragraphs: <String>[
      'Glorious Archangel St. Raphael, medicine of God, you were sent to heal '
          'Tobit of his blindness and to guide his son safely home.',
      'Be at my side in this sickness. Ask of God the healing he wills for '
          'me, and the peace to receive whatever he sends. Amen.',
    ],
    aboutText:
        'Raphael’s name means ‘God heals’. In the book '
        'of Tobit he travels as a companion before he is known as an angel.',
  );

  static const Prayer forTheSick = Prayer(
    title: 'For the Sick',
    attribution: 'Traditional',
    category: 'Illness',
    paragraphs: <String>[
      'O God, who gave your servants strength in their weakness, look kindly '
          'on your servant who is ill.',
      'Ease their pain, steady those who care for them, and let them know '
          'they are not alone in this. Through Christ our Lord. Amen.',
    ],
    aboutText:
        'Said at a bedside, or at a distance for someone who does not '
        'know it is being said.',
  );

  static const Prayer beforeSurgery = Prayer(
    title: 'Before Surgery',
    attribution: 'Composed for this collection',
    category: 'Surgery',
    paragraphs: <String>[
      'Lord, tomorrow I am put into other hands. Guide them, and steady mine.',
      'Whatever I wake to, let me wake to you. Amen.',
    ],
    aboutText:
        'Not a traditional text. For the night before, when there is '
        'nothing left to arrange.',
  );

  static const Prayer inTheWaitingRoom = Prayer(
    title: 'In the Waiting Room',
    attribution: 'Composed for this collection',
    category: 'Surgery',
    paragraphs: <String>[
      'Lord, the waiting is its own kind of work, and I am not good at it.',
      'Hold the one I love while I sit here unable to help. Keep me from '
          'imagining the worst, and give me something to do with my hands. '
          'Amen.',
    ],
    aboutText:
        'Not a traditional text. For the people who are not the '
        'patient.',
  );

  static const Prayer forRecovery = Prayer(
    title: 'For Recovery',
    attribution: 'Composed for this collection',
    category: 'Recovery',
    paragraphs: <String>[
      'Lord, the danger has passed and the getting well is slower than I '
          'expected.',
      'Give me patience with a body that will not hurry, and gratitude for '
          'every small return of strength. Amen.',
    ],
    aboutText:
        'Not a traditional text. For the long flat stretch after the '
        'crisis, which nobody warns you about.',
  );

  static const Prayer inChronicPain = Prayer(
    title: 'In Chronic Pain',
    attribution: 'Composed for this collection',
    category: 'Chronic Pain',
    paragraphs: <String>[
      'Lord, I have asked for this to be taken away, and it has not been '
          'taken away.',
      'Then be in it with me. Let it not make me bitter, or small, or '
          'unreachable. Amen.',
    ],
    aboutText:
        'Not a traditional text. For those who must ask daily and '
        'have stopped expecting a different answer.',
  );

  static const Prayer forCaregivers = Prayer(
    title: 'For Those Who Tend the Sick',
    attribution: 'Composed for this collection',
    category: 'Caregivers',
    paragraphs: <String>[
      'Lord, I am tired in a way that sleep does not fix.',
      'Give me strength for one more day of this, patience when I have spent '
          'my own, and someone to notice that I am carrying it. Amen.',
    ],
    aboutText:
        'Not a traditional text. For the person who is well, and '
        'exhausted.',
  );

  static const Prayer forAParentAtTheBedside = Prayer(
    title: "A Parent's Prayer at the Bedside",
    attribution: 'Composed for this collection',
    category: 'A Sick Child',
    paragraphs: <String>[
      'Lord, you know what it is to watch a child suffer, and I would take '
          'this from them if I could.',
      'Since I cannot, put your hand where mine cannot reach. Hold them '
          'through this night, and hold me. Amen.',
    ],
    aboutText: 'Not a traditional text. For the chair beside the bed.',
  );

  static const Prayer beforeADiagnosis = Prayer(
    title: 'Waiting on Results',
    attribution: 'Composed for this collection',
    category: 'Before a Diagnosis',
    paragraphs: <String>[
      'Lord, I do not know yet, and the not knowing is eating me.',
      'Whatever the answer is, it is already true and you already know it. '
          'Let me rest in that until I am told. Amen.',
    ],
    aboutText:
        'Not a traditional text. For the days between the test and '
        'the telephone call.',
  );

  static const Prayer forMentalHealth = Prayer(
    title: 'For a Troubled Mind',
    attribution: 'Composed for this collection',
    category: 'Mental Health',
    paragraphs: <String>[
      'Lord, my own mind is turned against me, and I cannot reason my way '
          'out of it.',
      'Send me help that has hands — doctors, friends, medicine, morning. And '
          'stay with me in the meantime. Amen.',
    ],
    aboutText:
        'Not a traditional text. Written to sit alongside treatment '
        'rather than in place of it.',
  );

  static const Section sectionIV = Section(
    numeral: 'IV',
    name: 'Healing',
    subtitle: 'Prayer to St. Raphael · For the Sick',
    needs: <Need>[
      Need(
        name: 'Illness',
        description: 'For someone who is sick, near or far',
        prayers: <Prayer>[toStRaphael, forTheSick],
      ),
      Need(
        name: 'Surgery',
        description: 'The night before, and the waiting room',
        prayers: <Prayer>[beforeSurgery, inTheWaitingRoom],
      ),
      Need(
        name: 'Recovery',
        description: 'Slow days of getting well again',
        prayers: <Prayer>[forRecovery],
      ),
      Need(
        name: 'Chronic Pain',
        description: 'When healing is asked for daily',
        prayers: <Prayer>[inChronicPain],
      ),
      Need(
        name: 'Caregivers',
        description: 'Strength for those who tend the sick',
        prayers: <Prayer>[forCaregivers],
      ),
      Need(
        name: 'Mental Health',
        description: 'Depression, anxiety, a troubled mind',
        prayers: <Prayer>[forMentalHealth],
      ),
      Need(
        name: 'A Sick Child',
        description: "A parent's prayer at the bedside",
        prayers: <Prayer>[forAParentAtTheBedside],
      ),
      Need(
        name: 'Before a Diagnosis',
        description: 'Waiting on results, fearing the worst',
        prayers: <Prayer>[beforeADiagnosis],
      ),
    ],
  );

  static const Prayer comeHolySpirit = Prayer(
    title: 'Come, Holy Spirit',
    attribution: 'Traditional',
    category: 'Asking for Light',
    paragraphs: <String>[
      'Come, Holy Spirit, fill the hearts of your faithful and kindle in '
          'them the fire of your love. Send forth your Spirit and they shall '
          'be created, and you shall renew the face of the earth.',
      'O God, who by the light of the Holy Spirit did instruct the hearts of '
          'the faithful, grant that by the same Holy Spirit we may be truly '
          'wise and ever rejoice in his consolation. Through Christ our Lord. '
          'Amen.',
    ],
    aboutText:
        'Said before anything that needs deciding, and at the opening '
        'of councils, synods and examinations alike.',
  );

  static const Prayer veniCreator = Prayer(
    title: 'Veni Creator Spiritus',
    attribution: 'Attributed to Rabanus Maurus, ninth century',
    category: 'Asking for Light',
    paragraphs: <String>[
      'Come, Creator Spirit, visit the minds of those who are yours; fill '
          'with heavenly grace the hearts that you have made.',
      'You who are called the Paraclete, gift of God most high, living '
          'fountain, fire, love, and anointing of the soul.',
      'Kindle a light in our senses, pour love into our hearts, and '
          'strengthen our weak bodies with your unfailing power. Amen.',
    ],
    aboutText:
        'The hymn of Pentecost, sung also at ordinations and at the '
        'election of a pope.',
  );

  static const Prayer prayerOfDiscernment = Prayer(
    title: 'Before a Decision',
    attribution: 'Composed for this collection',
    category: 'Discernment',
    paragraphs: <String>[
      'Lord, I want to choose well, and I am not sure I can tell my own will '
          'from yours.',
      'Quiet what I want long enough to hear what you want. And when I have '
          'chosen as honestly as I can, give me the peace to stop weighing '
          'it. Amen.',
    ],
    aboutText:
        'Not a traditional text. For the point where more thinking '
        'has stopped helping.',
  );

  static const Prayer stThomasBeforeStudy = Prayer(
    title: 'Before Study',
    attribution: 'St. Thomas Aquinas, 1225–1274',
    category: 'Discernment',
    paragraphs: <String>[
      'Creator of all things, true source of light and wisdom, pour forth a '
          'ray of your brightness into the darkened places of my mind.',
      'Give me a keen understanding, a retentive memory, and the grace to '
          'begin well, to go on rightly, and to finish what I begin. Through '
          'Christ our Lord. Amen.',
    ],
    aboutText:
        'Aquinas said this before writing. Kept by students and '
        'scholars ever since.',
  );

  static const Prayer prayerForGuidanceInDoubt = Prayer(
    title: 'Lead, Kindly Light',
    attribution: 'St. John Henry Newman, 1833',
    category: 'When the Way Is Unclear',
    paragraphs: <String>[
      'Lead, kindly Light, amid the encircling gloom, lead thou me on. The '
          'night is dark, and I am far from home; lead thou me on.',
      'Keep thou my feet; I do not ask to see the distant scene — one step '
          'enough for me.',
    ],
    aboutText:
        'Written by Newman becalmed on a boat off Sardinia, ill and '
        'unable to get home. One step is all it asks for.',
  );

  static const Section sectionV = Section(
    numeral: 'V',
    name: 'Guidance & Wisdom',
    subtitle: 'Come, Holy Spirit · Lead, Kindly Light',
    needs: <Need>[
      Need(
        name: 'Asking for Light',
        description: 'Before anything that must be decided',
        prayers: <Prayer>[comeHolySpirit, veniCreator],
      ),
      Need(
        name: 'Discernment',
        description: 'Telling your own will from God’s',
        prayers: <Prayer>[prayerOfDiscernment, stThomasBeforeStudy],
      ),
      Need(
        name: 'When the Way Is Unclear',
        description: 'One step is enough',
        prayers: <Prayer>[prayerForGuidanceInDoubt],
      ),
    ],
  );

  static const Prayer confiteor = Prayer(
    title: 'The Confiteor',
    attribution: 'Traditional',
    category: 'Asking Forgiveness',
    paragraphs: <String>[
      'I confess to almighty God, and to you, my brothers and sisters, that '
          'I have greatly sinned, in my thoughts and in my words, in what I '
          'have done and in what I have failed to do.',
      'Therefore I ask blessed Mary ever-Virgin, all the angels and saints, '
          'and you, my brothers and sisters, to pray for me to the Lord our '
          'God. Amen.',
    ],
    aboutText:
        'Said at the beginning of Mass, before anything else is '
        'asked for.',
  );

  static const Prayer psalmFiftyOne = Prayer(
    title: 'Have Mercy on Me (Psalm 51)',
    attribution: 'The Psalter',
    category: 'Asking Forgiveness',
    paragraphs: <String>[
      'Have mercy on me, O God, according to thy great mercy; and according '
          'to the multitude of thy tender mercies, blot out my iniquity.',
      'Wash me yet more from my iniquity, and cleanse me from my sin. For I '
          'know my iniquity, and my sin is always before me.',
      'Create a clean heart in me, O God, and renew a right spirit within my '
          'bowels. Cast me not away from thy face, and take not thy holy '
          'spirit from me.',
    ],
    aboutText:
        'The Miserere. The psalm of repentance, said on Fridays and '
        'in every penitential season.',
  );

  static const Prayer divineMercyChaplet = Prayer(
    title: 'Chaplet of Divine Mercy',
    attribution: 'St. Faustina Kowalska, 1935',
    category: 'Trusting Mercy',
    paragraphs: <String>[
      'Eternal Father, I offer you the Body and Blood, Soul and Divinity of '
          'your dearly beloved Son, our Lord Jesus Christ, in atonement for '
          'our sins and those of the whole world.',
      'For the sake of his sorrowful Passion, have mercy on us and on the '
          'whole world.',
      'Holy God, Holy Mighty One, Holy Immortal One, have mercy on us and on '
          'the whole world.',
    ],
    aboutText:
        'Prayed on rosary beads, most often at three in the '
        'afternoon. These are the words repeated on the decades.',
  );

  static const Prayer jesusPrayer = Prayer(
    title: 'The Jesus Prayer',
    attribution: 'The Desert Fathers',
    category: 'Trusting Mercy',
    paragraphs: <String>[
      'Lord Jesus Christ, Son of God, have mercy on me, a sinner.',
    ],
    aboutText:
        'One line, repeated until it says itself. The prayer of the '
        'Christian East, and of anyone who has run out of words.',
  );

  static const Prayer forgivingAnother = Prayer(
    title: 'To Forgive Someone',
    attribution: 'Composed for this collection',
    category: 'Forgiving Others',
    paragraphs: <String>[
      'Lord, I have been asked to forgive, and I do not want to, and I am '
          'not going to pretend otherwise in front of you.',
      'Make me willing to be made willing. Take the part of this I cannot '
          'put down myself. Amen.',
    ],
    aboutText:
        'Not a traditional text. For the stage before forgiveness, '
        'which is usually where people actually are.',
  );

  static const Section sectionVI = Section(
    numeral: 'VI',
    name: 'Forgiveness & Mercy',
    subtitle: 'Act of Contrition · Chaplet of Divine Mercy',
    needs: <Need>[
      Need(
        name: 'Asking Forgiveness',
        description: 'Before confession, and after failing again',
        prayers: <Prayer>[actOfContritionShort, confiteor, psalmFiftyOne],
      ),
      Need(
        name: 'Trusting Mercy',
        description: 'When you cannot believe you are forgiven',
        prayers: <Prayer>[divineMercyChaplet, jesusPrayer],
      ),
      Need(
        name: 'Forgiving Others',
        description: 'The debt you are asked to let go',
        prayers: <Prayer>[forgivingAnother],
      ),
    ],
  );

  static const Prayer stMichael = Prayer(
    title: 'Prayer to St. Michael',
    attribution: 'Pope Leo XIII, 1886',
    category: 'Against Evil',
    paragraphs: <String>[
      'St. Michael the Archangel, defend us in battle. Be our protection '
          'against the wickedness and snares of the devil.',
      'May God rebuke him, we humbly pray; and do thou, O Prince of the '
          'heavenly host, by the power of God, cast into hell Satan and all '
          'the evil spirits who prowl through the world seeking the ruin of '
          'souls. Amen.',
    ],
    aboutText:
        'Composed by Leo XIII and said after Low Mass for most of the '
        'twentieth century.',
  );

  static const Prayer psalmNinetyOne = Prayer(
    title: 'Under His Wings (Psalm 91)',
    attribution: 'The Psalter',
    category: 'Against Evil',
    paragraphs: <String>[
      'He that dwelleth in the aid of the Most High shall abide under the '
          'protection of the God of heaven.',
      'He shall overshadow thee with his shoulders, and under his wings thou '
          'shalt trust. Thou shalt not be afraid of the terror of the night, '
          'nor of the arrow that flieth in the day.',
      'For he hath given his angels charge over thee, to keep thee in all thy '
          'ways.',
    ],
    aboutText:
        'The psalm of Compline on Sundays, and the psalm read over '
        'anyone setting out into danger.',
  );

  static const Prayer breastplate = Prayer(
    title: "St. Patrick's Breastplate",
    attribution: 'Attributed to St. Patrick, fifth century',
    category: 'Through the Day',
    paragraphs: <String>[
      'Christ with me, Christ before me, Christ behind me, Christ in me, '
          'Christ beneath me, Christ above me.',
      'Christ on my right, Christ on my left, Christ when I lie down, Christ '
          'when I sit down, Christ when I arise.',
      'Christ in the heart of everyone who thinks of me, Christ in the mouth '
          'of everyone who speaks of me, Christ in every eye that sees me, '
          'Christ in every ear that hears me.',
    ],
    aboutText:
        'The Lorica — armour said on rising. This is the best known '
        'part of a much longer Irish hymn.',
  );

  static const Prayer forTravellers = Prayer(
    title: 'For a Journey',
    attribution: 'Traditional',
    category: 'Travel',
    paragraphs: <String>[
      'O God, who brought Abraham out of his land and kept him unharmed on '
          'all his journeys, keep us, your servants, on the road we now take.',
      'Be to us a shade in the heat, a shelter in the rain, a support in '
          'weariness, and bring us safely home. Through Christ our Lord. Amen.',
    ],
    aboutText: 'From the itinerarium, the blessing said before setting out.',
  );

  static const Prayer forAHome = Prayer(
    title: 'Blessing of a Home',
    attribution: 'Traditional',
    category: 'Home & Household',
    paragraphs: <String>[
      'Visit, O Lord, this dwelling, and drive far from it all the snares of '
          'the enemy.',
      'Let your holy angels dwell here to keep us in peace, and let your '
          'blessing be upon us always. Through Christ our Lord. Amen.',
    ],
    aboutText:
        'Said at Epiphany when the lintel is chalked, and whenever a '
        'family moves in.',
  );

  static const Section sectionVII = Section(
    numeral: 'VII',
    name: 'Protection',
    subtitle: "Prayer to St. Michael · St. Patrick's Breastplate",
    needs: <Need>[
      Need(
        name: 'Against Evil',
        description: 'When something is set against you',
        prayers: <Prayer>[stMichael, psalmNinetyOne],
      ),
      Need(
        name: 'Through the Day',
        description: 'Armour put on at rising',
        prayers: <Prayer>[breastplate, guardianAngel],
      ),
      Need(
        name: 'Travel',
        description: 'Setting out, and getting home',
        prayers: <Prayer>[forTravellers],
      ),
      Need(
        name: 'Home & Household',
        description: 'The place and the people in it',
        prayers: <Prayer>[forAHome],
      ),
    ],
  );

  static const Prayer teDeum = Prayer(
    title: 'Te Deum',
    attribution: 'Traditional, fourth century',
    category: 'Thanksgiving',
    paragraphs: <String>[
      'We praise thee, O God; we acknowledge thee to be the Lord. All the '
          'earth doth worship thee, the Father everlasting.',
      'To thee all angels cry aloud, the heavens and all the powers therein. '
          'Holy, holy, holy, Lord God of Sabaoth; heaven and earth are full '
          'of the majesty of thy glory.',
      'Day by day we magnify thee, and we worship thy name, ever world '
          'without end. Vouchsafe, O Lord, to keep us this day without sin.',
    ],
    aboutText:
        'Sung when there is something to thank God for publicly — the '
        'end of a war, the election of a pope, the close of a year.',
  );

  static const Prayer canticleOfTheSun = Prayer(
    title: 'Canticle of the Sun',
    attribution: 'St. Francis of Assisi, 1224',
    category: 'Thanksgiving',
    paragraphs: <String>[
      'Most high, all powerful, all good Lord, all praise is yours, all '
          'glory, all honour and all blessing.',
      'Praised be you, my Lord, with all your creatures, especially Brother '
          'Sun, who is the day, and through whom you give us light. He is '
          'beautiful and radiant in all his splendour, and bears a likeness '
          'of you, Most High One.',
      'Praised be you, my Lord, through Sister Moon and the stars; in the '
          'heavens you have made them bright, precious and fair.',
    ],
    aboutText:
        'Composed by Francis when he was nearly blind and in constant '
        'pain, which is worth knowing before reading it.',
  );

  static const Prayer psalmOneHundred = Prayer(
    title: 'Psalm 100',
    attribution: 'The Psalter',
    category: 'Thanksgiving',
    paragraphs: <String>[
      'Sing joyfully to God, all the earth: serve ye the Lord with gladness. '
          'Come in before his presence with exceeding great joy.',
      'Know ye that the Lord he is God: he made us, and not we ourselves. We '
          'are his people and the sheep of his pasture.',
      'Go ye into his gates with praise, into his courts with hymns: and give '
          'glory to him. For the Lord is sweet, his mercy endureth for ever.',
    ],
    aboutText:
        'The Jubilate. Said at Lauds, and whenever thanks needs a '
        'louder voice than usual.',
  );

  static const Prayer forSmallMercies = Prayer(
    title: 'For Small Mercies',
    attribution: 'Composed for this collection',
    category: 'Ordinary Days',
    paragraphs: <String>[
      'Lord, nothing happened today, and that is worth saying thank you for.',
      'For the ordinary hours, the people who were kind without noticing, and '
          'the trouble that did not come — thank you. Amen.',
    ],
    aboutText: 'Not a traditional text. For the days that are simply fine.',
  );

  static const Section sectionVIII = Section(
    numeral: 'VIII',
    name: 'Gratitude',
    subtitle: 'Te Deum · Canticle of the Sun',
    needs: <Need>[
      Need(
        name: 'Thanksgiving',
        description: 'When something has gone well',
        prayers: <Prayer>[teDeum, canticleOfTheSun, psalmOneHundred],
      ),
      Need(
        name: 'Ordinary Days',
        description: 'Thanks for a day that held nothing much',
        prayers: <Prayer>[forSmallMercies, graceAfterMeals],
      ),
    ],
  );

  static const Prayer magnificat = Prayer(
    title: 'The Magnificat',
    attribution: 'The words of Our Lady, Luke 1',
    category: 'Canticles',
    paragraphs: <String>[
      'My soul doth magnify the Lord, and my spirit hath rejoiced in God my '
          'Saviour. For he hath regarded the lowliness of his handmaiden; for '
          'behold, from henceforth all generations shall call me blessed.',
      'For he that is mighty hath magnified me, and holy is his name. And his '
          'mercy is on them that fear him throughout all generations.',
      'He hath put down the mighty from their seat, and hath exalted the '
          'humble and meek. He hath filled the hungry with good things, and '
          'the rich he hath sent empty away.',
    ],
    aboutText:
        'Mary’s answer to Elizabeth, and the canticle of '
        'Vespers every evening of the year.',
  );

  static const Prayer benedictus = Prayer(
    title: 'The Benedictus',
    attribution: 'The words of Zechariah, Luke 1',
    category: 'Canticles',
    paragraphs: <String>[
      'Blessed be the Lord God of Israel, for he hath visited and redeemed '
          'his people, and hath raised up a horn of salvation for us in the '
          'house of his servant David.',
      'Through the tender mercy of our God, whereby the dayspring from on '
          'high hath visited us, to give light to them that sit in darkness '
          'and in the shadow of death, and to guide our feet into the way of '
          'peace.',
    ],
    aboutText:
        'Sung by Zechariah when his speech returned at the naming of '
        'John. The canticle of Lauds, said at first light.',
  );

  static const Prayer nuncDimittis = Prayer(
    title: 'Nunc Dimittis',
    attribution: 'The words of Simeon, Luke 2',
    category: 'Canticles',
    paragraphs: <String>[
      'Lord, now lettest thou thy servant depart in peace, according to thy '
          'word.',
      'For mine eyes have seen thy salvation, which thou hast prepared before '
          'the face of all people: a light to lighten the Gentiles, and the '
          'glory of thy people Israel.',
    ],
    aboutText:
        'Said by an old man who had been promised he would not die '
        'before seeing the Messiah. The canticle of Compline.',
  );

  static const Prayer salveRegina = Prayer(
    title: 'Hail, Holy Queen',
    attribution: 'Traditional, eleventh century',
    category: 'Turning to Our Lady',
    paragraphs: <String>[
      'Hail, holy Queen, Mother of mercy, our life, our sweetness and our '
          'hope. To thee do we cry, poor banished children of Eve.',
      'To thee do we send up our sighs, mourning and weeping in this valley '
          'of tears. Turn then, most gracious advocate, thine eyes of mercy '
          'toward us, and after this our exile show unto us the blessed fruit '
          'of thy womb, Jesus.',
      'O clement, O loving, O sweet Virgin Mary. Pray for us, O holy Mother '
          'of God, that we may be made worthy of the promises of Christ. Amen.',
    ],
    aboutText:
        'The Salve Regina, sung at the close of the day and at the '
        'bedside of the dying.',
  );

  static const Prayer memorare = Prayer(
    title: 'The Memorare',
    attribution: 'Attributed to St. Bernard of Clairvaux',
    category: 'Turning to Our Lady',
    paragraphs: <String>[
      'Remember, O most gracious Virgin Mary, that never was it known that '
          'anyone who fled to thy protection, implored thy help, or sought '
          'thy intercession was left unaided.',
      'Inspired by this confidence, I fly unto thee, O Virgin of virgins, my '
          'mother. To thee do I come, before thee I stand, sinful and '
          'sorrowful. O Mother of the Word Incarnate, despise not my '
          'petitions, but in thy mercy hear and answer me. Amen.',
    ],
    aboutText:
        'Said when there is nothing left to try. Its whole argument '
        'is that no one has been turned away yet.',
  );

  static const Section sectionIX = Section(
    numeral: 'IX',
    name: 'Hope & Joy',
    subtitle: 'The Magnificat · Hail, Holy Queen',
    needs: <Need>[
      Need(
        name: 'Canticles',
        description: 'The songs the Church sings daily',
        prayers: <Prayer>[magnificat, benedictus, nuncDimittis],
      ),
      Need(
        name: 'Turning to Our Lady',
        description: 'When you need someone to ask for you',
        prayers: <Prayer>[salveRegina, memorare],
      ),
    ],
  );

  static const Prayer toStJoseph = Prayer(
    title: 'To St. Joseph',
    attribution: 'Traditional',
    category: 'For the Family',
    paragraphs: <String>[
      'To you, O blessed Joseph, we come in our tribulation, and having '
          'implored the help of your most holy spouse, we confidently ask '
          'your patronage also.',
      'Guardian of the Holy Family, defend the children God has given us. '
          'Most loving father, keep from us all blight of error and '
          'corruption, and graciously assist us from heaven in our struggle '
          'with the powers of darkness. Amen.',
    ],
    aboutText:
        'Joseph is patron of the universal Church, and of fathers, '
        'workers and the dying.',
  );

  static const Prayer forChildren = Prayer(
    title: 'For My Children',
    attribution: 'Composed for this collection',
    category: 'For the Family',
    paragraphs: <String>[
      'Lord, they are yours before they are mine, and you love them better '
          'than I know how to.',
      'Keep them where I cannot follow. Give me the wisdom to hold them and '
          'the grace to let them go. Amen.',
    ],
    aboutText:
        'Not a traditional text. For parents of children of any age, '
        'including the grown ones.',
  );

  static const Prayer forASpouse = Prayer(
    title: 'For a Marriage',
    attribution: 'Composed for this collection',
    category: 'Husband & Wife',
    paragraphs: <String>[
      'Lord, we promised more than we understood, and we have kept it '
          'imperfectly.',
      'Renew what has worn thin between us. Make us patient where we were '
          'sharp, and kind before we are right. Amen.',
    ],
    aboutText:
        'Not a traditional text. For an ordinary marriage on an '
        'ordinary week.',
  );

  static const Prayer forAFriendship = Prayer(
    title: 'For Someone I Have Hurt',
    attribution: 'Composed for this collection',
    category: 'Difficult Relationships',
    paragraphs: <String>[
      'Lord, I did the damage and I would rather not look at it.',
      'Give me the courage to say so plainly, without excusing it, and the '
          'humility to accept whatever comes back. Amen.',
    ],
    aboutText:
        'Not a traditional text. For before the conversation, not '
        'after it.',
  );

  static const Prayer toStAnne = Prayer(
    title: 'To St. Anne',
    attribution: 'Traditional',
    category: 'Grandparents & Elders',
    paragraphs: <String>[
      'Good St. Anne, mother of Mary and grandmother of our Lord, you know '
          'the long love of a family carried across generations.',
      'Pray for those who have grown old in our house, for those who care for '
          'them, and for the children who will remember them. Amen.',
    ],
    aboutText:
        'Anne and Joachim are the patrons of grandparents; their '
        'feast is kept in July.',
  );

  static const Section sectionX = Section(
    numeral: 'X',
    name: 'Family & Relationships',
    subtitle: 'To St. Joseph · Blessing of a Home',
    needs: <Need>[
      Need(
        name: 'For the Family',
        description: 'The household, and the children in it',
        prayers: <Prayer>[toStJoseph, forChildren, forAHome],
      ),
      Need(
        name: 'Husband & Wife',
        description: 'The promise, kept imperfectly',
        prayers: <Prayer>[forASpouse],
      ),
      Need(
        name: 'Difficult Relationships',
        description: 'Where something has been broken',
        prayers: <Prayer>[forAFriendship, forgivingAnother],
      ),
      Need(
        name: 'Grandparents & Elders',
        description: 'Those who came before, and are still here',
        prayers: <Prayer>[toStAnne],
      ),
    ],
  );

  static const Prayer beforeWork = Prayer(
    title: 'Before Work',
    attribution: 'Traditional',
    category: 'Daily Work',
    paragraphs: <String>[
      'Direct, we beseech thee, O Lord, our actions by thy holy inspirations, '
          'and carry them on by thy gracious assistance,',
      'that every prayer and work of ours may begin always with thee, and '
          'through thee be happily ended. Amen.',
    ],
    aboutText:
        'The Actiones Nostras, said at the start of the working day '
        'and before any undertaking.',
  );

  static const Prayer toStJosephTheWorker = Prayer(
    title: 'To St. Joseph the Worker',
    attribution: 'Traditional',
    category: 'Daily Work',
    paragraphs: <String>[
      'Glorious St. Joseph, model of all who labour, obtain for me the grace '
          'to work in a spirit of penance, to work above all with purity of '
          'intention,',
      'and to work with gratitude and joy, counting it an honour to use the '
          'gifts I have received. Amen.',
    ],
    aboutText:
        'Joseph is remembered as a carpenter first. His feast as '
        'Worker falls on the first of May.',
  );

  static const Prayer forEmployment = Prayer(
    title: 'Looking for Work',
    attribution: 'Composed for this collection',
    category: 'Money & Work Worries',
    paragraphs: <String>[
      'Lord, I have asked and been refused, and it is starting to feel '
          'personal.',
      'Keep me from despair and from bitterness. Open a door, and in the '
          'meantime hold my sense of my own worth steady. Amen.',
    ],
    aboutText:
        'Not a traditional text. For the months rather than the '
        'interview.',
  );

  static const Prayer worriedAboutMoney = Prayer(
    title: 'Worried About Money',
    attribution: 'Composed for this collection',
    category: 'Money & Work Worries',
    paragraphs: <String>[
      'Lord, the sums do not work and I have done them many times.',
      'Give us this day our daily bread — I have said it all my life and I am '
          'saying it now with meaning. Amen.',
    ],
    aboutText:
        'Not a traditional text. Leans on the one petition of the Our '
        'Father that is about food and rent.',
  );

  static const Section sectionXI = Section(
    numeral: 'XI',
    name: 'Work & Finances',
    subtitle: 'Before Work · To St. Joseph the Worker',
    needs: <Need>[
      Need(
        name: 'Daily Work',
        description: 'Offering the hours you are paid for',
        prayers: <Prayer>[beforeWork, toStJosephTheWorker],
      ),
      Need(
        name: 'Money & Work Worries',
        description: 'When the sums do not work',
        prayers: <Prayer>[forEmployment, worriedAboutMoney],
      ),
    ],
  );

  static const Prayer animaChristi = Prayer(
    title: 'Anima Christi',
    attribution: 'Traditional, fourteenth century',
    category: 'After Communion',
    paragraphs: <String>[
      'Soul of Christ, sanctify me. Body of Christ, save me. Blood of Christ, '
          'inebriate me. Water from the side of Christ, wash me.',
      'Passion of Christ, strengthen me. O good Jesus, hear me. Within thy '
          'wounds hide me. Suffer me not to be separated from thee.',
      'From the malicious enemy defend me. In the hour of my death call me, '
          'and bid me come unto thee, that with thy saints I may praise thee '
          'for ever and ever. Amen.',
    ],
    aboutText:
        'Said in thanksgiving after Communion, and set by Ignatius at '
        'the head of the Spiritual Exercises.',
  );

  static const Prayer adoroTeDevote = Prayer(
    title: 'Adoro Te Devote',
    attribution: 'St. Thomas Aquinas, 1225–1274',
    category: 'After Communion',
    paragraphs: <String>[
      'Godhead here in hiding, whom I do adore, masked by these bare shadows, '
          'shape and nothing more.',
      'Seeing, touching, tasting are in thee deceived; how says trusty '
          'hearing? That shall be believed. What God’s Son has told me, take '
          'for truth I do; truth himself speaks truly, or there’s nothing '
          'true.',
    ],
    aboutText:
        'Aquinas wrote it for Corpus Christi. This is Gerard Manley '
        'Hopkins’ English of it.',
  );

  static const Prayer actOfFaith = Prayer(
    title: 'Act of Faith',
    attribution: 'Traditional',
    category: 'The Three Acts',
    paragraphs: <String>[
      'O my God, I firmly believe that thou art one God in three divine '
          'Persons, Father, Son and Holy Spirit.',
      'I believe that thy divine Son became man and died for our sins, and '
          'that he will come to judge the living and the dead. I believe '
          'these and all the truths which the holy Catholic Church teaches, '
          'because thou hast revealed them, who canst neither deceive nor be '
          'deceived. Amen.',
    ],
    aboutText:
        'The first of the three theological acts, learned together '
        'and said together.',
  );

  static const Prayer actOfHope = Prayer(
    title: 'Act of Hope',
    attribution: 'Traditional',
    category: 'The Three Acts',
    paragraphs: <String>[
      'O my God, relying on thy almighty power and infinite mercy and '
          'promises, I hope to obtain pardon of my sins, the help of thy '
          'grace, and life everlasting,',
      'through the merits of Jesus Christ, my Lord and Redeemer. Amen.',
    ],
    aboutText:
        'Hope, in the old sense: not optimism, but expectation '
        'grounded on a promise.',
  );

  static const Prayer actOfLove = Prayer(
    title: 'Act of Love',
    attribution: 'Traditional',
    category: 'The Three Acts',
    paragraphs: <String>[
      'O my God, I love thee above all things, with my whole heart and soul, '
          'because thou art all good and worthy of all my love.',
      'I love my neighbour as myself for the love of thee. I forgive all who '
          'have injured me, and ask pardon of all whom I have injured. Amen.',
    ],
    aboutText: 'The last line is the hard one, and it is not optional.',
  );

  static const Prayer whenFaithIsThin = Prayer(
    title: 'When Faith Is Thin',
    attribution: 'Composed for this collection',
    category: 'Doubt & Dryness',
    paragraphs: <String>[
      'Lord, I believe; help thou mine unbelief.',
      'Nothing has felt like anything for a long time. I am here anyway. Let '
          'that be the prayer. Amen.',
    ],
    aboutText:
        'Not a traditional text, though its first line is the '
        'father’s cry in Mark 9. For dry seasons, which are ordinary.',
  );

  static const Section sectionXII = Section(
    numeral: 'XII',
    name: 'Faith & Spiritual Growth',
    subtitle: 'Anima Christi · Acts of Faith, Hope and Love',
    needs: <Need>[
      Need(
        name: 'After Communion',
        description: 'Thanksgiving at the altar rail',
        prayers: <Prayer>[animaChristi, adoroTeDevote],
      ),
      Need(
        name: 'The Three Acts',
        description: 'Faith, hope and love, said plainly',
        prayers: <Prayer>[actOfFaith, actOfHope, actOfLove],
      ),
      Need(
        name: 'Doubt & Dryness',
        description: 'When nothing feels like anything',
        prayers: <Prayer>[whenFaithIsThin],
      ),
    ],
  );

  static const Prayer prayerOfStFrancis = Prayer(
    title: 'Make Me an Instrument of Your Peace',
    attribution: 'Anonymous, first printed 1912',
    category: 'How to Live',
    paragraphs: <String>[
      'Lord, make me an instrument of your peace. Where there is hatred, let '
          'me sow love; where there is injury, pardon; where there is doubt, '
          'faith; where there is despair, hope; where there is darkness, '
          'light; where there is sadness, joy.',
      'O divine Master, grant that I may not so much seek to be consoled as '
          'to console; to be understood as to understand; to be loved as to '
          'love.',
      'For it is in giving that we receive; it is in pardoning that we are '
          'pardoned; and it is in dying that we are born to eternal life. '
          'Amen.',
    ],
    aboutText:
        'Long attributed to St. Francis, though it first appears in a '
        'French magazine in 1912. Called the Peace Prayer.',
  );

  static const Prayer litanyOfHumility = Prayer(
    title: 'Litany of Humility',
    attribution: 'Cardinal Rafael Merry del Val, 1865–1930',
    category: 'How to Live',
    paragraphs: <String>[
      'O Jesus, meek and humble of heart, hear me.',
      'From the desire of being esteemed, from the desire of being loved, '
          'from the desire of being extolled, from the desire of being '
          'honoured, from the desire of being praised — deliver me, Jesus.',
      'From the fear of being humiliated, from the fear of being despised, '
          'from the fear of being forgotten, from the fear of being wronged — '
          'deliver me, Jesus.',
      'That others may be loved more than I, that others may be esteemed more '
          'than I, that others may become holier than I, provided that I '
          'become as holy as I should — Jesus, grant me the grace to desire '
          'it.',
    ],
    aboutText:
        'Merry del Val was Secretary of State to Pius X and said this '
        'daily after Mass. Uncomfortable on purpose.',
  );

  static const Prayer radiatingChrist = Prayer(
    title: 'Radiating Christ',
    attribution: 'St. John Henry Newman, 1801–1890',
    category: 'How to Live',
    paragraphs: <String>[
      'Dear Jesus, help me to spread your fragrance everywhere I go. Flood my '
          'soul with your spirit and life.',
      'Penetrate and possess my whole being so utterly that all my life may '
          'only be a radiance of yours. Shine through me and be so in me that '
          'every soul I come in contact with may feel your presence in my '
          'soul.',
      'Let them look up and see no longer me, but only Jesus. Amen.',
    ],
    aboutText:
        'From a longer meditation of Newman’s, and a favourite of '
        'Mother Teresa, whose sisters say it daily.',
  );

  static const Prayer forHumilityInService = Prayer(
    title: 'Before Serving Someone',
    attribution: 'Composed for this collection',
    category: 'Serving Others',
    paragraphs: <String>[
      'Lord, let me help without needing to be thanked for it.',
      'Keep my hands useful and my motives clean, and if neither is possible '
          'today, let the work be done anyway. Amen.',
    ],
    aboutText:
        'Not a traditional text. For volunteers, carers, and anyone '
        'who has noticed their own motives.',
  );

  static const Section sectionXIII = Section(
    numeral: 'XIII',
    name: 'The Christian Life',
    subtitle: 'Peace Prayer · Litany of Humility',
    needs: <Need>[
      Need(
        name: 'How to Live',
        description: 'The shape a Christian life is meant to take',
        prayers: <Prayer>[prayerOfStFrancis, litanyOfHumility, radiatingChrist],
      ),
      Need(
        name: 'Serving Others',
        description: 'Work done for someone else',
        prayers: <Prayer>[forHumilityInService],
      ),
    ],
  );

  static const Prayer eternalRest = Prayer(
    title: 'Eternal Rest',
    attribution: 'Traditional',
    category: 'For the Dead',
    paragraphs: <String>[
      'Eternal rest grant unto them, O Lord, and let perpetual light shine '
          'upon them.',
      'May they rest in peace. Amen. May their souls, and the souls of all '
          'the faithful departed, through the mercy of God, rest in peace. '
          'Amen.',
    ],
    aboutText:
        'The Requiem aeternam. Said at a graveside, at the news of a '
        'death, and every November for the holy souls.',
  );

  static const Prayer inParadisum = Prayer(
    title: 'In Paradisum',
    attribution: 'The Roman Rite',
    category: 'For the Dead',
    paragraphs: <String>[
      'May the angels lead you into paradise; may the martyrs receive you at '
          'your coming, and lead you into the holy city, Jerusalem.',
      'May a choir of angels receive you, and with Lazarus, who once was '
          'poor, may you have eternal rest.',
    ],
    aboutText:
        'Sung as the coffin is carried out of the church. The last '
        'thing the Church says over a body.',
  );

  static const Prayer forTheGrieving = Prayer(
    title: 'For Those Left Behind',
    attribution: 'Composed for this collection',
    category: 'Grief',
    paragraphs: <String>[
      'Lord, everyone has gone home and the house is very quiet.',
      'I do not want to be told it will pass. Sit with me in it, and keep me '
          'from turning away from the people who are still here. Amen.',
    ],
    aboutText:
        'Not a traditional text. For the weeks after the funeral, '
        'when the calls stop.',
  );

  static const Prayer forAHappyDeath = Prayer(
    title: 'For a Happy Death',
    attribution: 'Traditional',
    category: 'Facing Death',
    paragraphs: <String>[
      'O Jesus, while I still have the use of my senses, I offer you the '
          'sufferings of my last agony and the moment of my death.',
      'Jesus, Mary and Joseph, I give you my heart and my soul. Jesus, Mary '
          'and Joseph, assist me in my last agony. Jesus, Mary and Joseph, '
          'may I breathe forth my soul in peace with you. Amen.',
    ],
    aboutText:
        'Said long before it is needed. Joseph is the patron of a '
        'good death, having died with Jesus and Mary beside him.',
  );

  static const Section sectionXIV = Section(
    numeral: 'XIV',
    name: 'Times of Loss',
    subtitle: 'Eternal Rest · In Paradisum',
    needs: <Need>[
      Need(
        name: 'For the Dead',
        description: 'Praying for those who have gone',
        prayers: <Prayer>[eternalRest, inParadisum],
      ),
      Need(
        name: 'Grief',
        description: 'The weeks after everyone goes home',
        prayers: <Prayer>[forTheGrieving, outOfTheDepths],
      ),
      Need(
        name: 'Facing Death',
        description: 'Your own, or someone else’s, close at hand',
        prayers: <Prayer>[forAHappyDeath, nuncDimittis],
      ),
    ],
  );

  static const Prayer forPeace = Prayer(
    title: 'For Peace',
    attribution: 'Traditional',
    category: 'Peace & Conflict',
    paragraphs: <String>[
      'O God, from whom come holy desires, right counsels and just works, '
          'give to your servants that peace which the world cannot give,',
      'that our hearts may be set to obey your commandments, and that, '
          'delivered from the fear of our enemies, we may pass our time in '
          'rest and quietness. Through Christ our Lord. Amen.',
    ],
    aboutText:
        'The collect for peace, said at Vespers and in every time of '
        'war.',
  );

  static const Prayer forThoseWhoGovern = Prayer(
    title: 'For Those Who Govern',
    attribution: 'Traditional',
    category: 'Peace & Conflict',
    paragraphs: <String>[
      'Almighty God, from whom all authority comes, guide those who hold '
          'power over others.',
      'Give them wisdom to see what is right, courage to do it, and the '
          'humility to remember they will answer for it. Amen.',
    ],
    aboutText:
        'Prayed for whoever holds office, not only for those one '
        'voted for.',
  );

  static const Prayer forThePoor = Prayer(
    title: 'For the Poor and Forgotten',
    attribution: 'Composed for this collection',
    category: 'The Forgotten',
    paragraphs: <String>[
      'Lord, there are people sleeping tonight in doorways I walked past '
          'today.',
      'Do not let me get used to it. Move the hands that can help, and let '
          'mine be among them. Amen.',
    ],
    aboutText:
        'Not a traditional text. Written to be uncomfortable to pray '
        'without acting.',
  );

  static const Prayer forTheChurch = Prayer(
    title: 'For the Church',
    attribution: 'Composed for this collection',
    category: 'The Church',
    paragraphs: <String>[
      'Lord, your Church has wounded people who came to her for shelter, and '
          'that is not a small thing.',
      'Purify her. Protect the vulnerable, expose what needs exposing, and '
          'keep me faithful without being blind. Amen.',
    ],
    aboutText: 'Not a traditional text.',
  );

  static const Section sectionXV = Section(
    numeral: 'XV',
    name: 'Society & the World',
    subtitle: 'For Peace · For Those Who Govern',
    needs: <Need>[
      Need(
        name: 'Peace & Conflict',
        description: 'For nations, and for those who lead them',
        prayers: <Prayer>[forPeace, forThoseWhoGovern],
      ),
      Need(
        name: 'The Forgotten',
        description: 'Those the world walks past',
        prayers: <Prayer>[forThePoor],
      ),
      Need(
        name: 'The Church',
        description: 'For her purification and her people',
        prayers: <Prayer>[forTheChurch],
      ),
    ],
  );

  static const Prayer oComeEmmanuel = Prayer(
    title: 'O Come, O Come, Emmanuel',
    attribution: 'From the O Antiphons, twelfth century',
    category: 'Advent',
    paragraphs: <String>[
      'O come, O come, Emmanuel, and ransom captive Israel, that mourns in '
          'lonely exile here until the Son of God appear.',
      'Rejoice! Rejoice! Emmanuel shall come to thee, O Israel.',
      'O come, thou Dayspring, come and cheer our spirits by thine advent '
          'here; disperse the gloomy clouds of night, and death’s dark '
          'shadows put to flight.',
    ],
    aboutText:
        'A verse rendering of the O Antiphons, sung at Vespers on the '
        'seven days before Christmas Eve.',
  );

  static const Prayer atTheCrib = Prayer(
    title: 'At the Crib',
    attribution: 'Composed for this collection',
    category: 'Christmas',
    paragraphs: <String>[
      'Lord, you came as something small enough to be carried, and cold '
          'enough to need wrapping.',
      'Be born again where I am hardest, and let me kneel where the shepherds '
          'knelt. Amen.',
    ],
    aboutText:
        'Not a traditional text. For the crib at home, or the one in '
        'the side chapel.',
  );

  static const Prayer stationsOfTheCross = Prayer(
    title: 'Before the Stations of the Cross',
    attribution: 'Traditional',
    category: 'Lent',
    paragraphs: <String>[
      'We adore thee, O Christ, and we bless thee, because by thy holy Cross '
          'thou hast redeemed the world.',
      'My Lord Jesus Christ, thou hast made this journey to die for me with '
          'unspeakable love; and I have so many times unworthily abandoned '
          'thee. I love thee with my whole heart, and I repent of having '
          'offended thee. Amen.',
    ],
    aboutText:
        'Said at each of the fourteen stations, walked on the Fridays '
        'of Lent.',
  );

  static const Prayer reginaCaeli = Prayer(
    title: 'Regina Caeli',
    attribution: 'Traditional, twelfth century',
    category: 'Easter',
    paragraphs: <String>[
      'Queen of heaven, rejoice, alleluia. For he whom you were worthy to '
          'bear, alleluia, has risen as he said, alleluia. Pray for us to '
          'God, alleluia.',
      'Rejoice and be glad, O Virgin Mary, alleluia. For the Lord has truly '
          'risen, alleluia.',
    ],
    aboutText:
        'Replaces the Angelus through Eastertide, from Easter Sunday '
        'to Pentecost, and is said standing.',
  );

  static const Prayer atPentecost = Prayer(
    title: 'Veni Sancte Spiritus',
    attribution: 'Attributed to Stephen Langton, thirteenth century',
    category: 'Pentecost',
    paragraphs: <String>[
      'Come, Holy Spirit, and send forth from heaven the ray of your light. '
          'Come, father of the poor; come, giver of gifts; come, light of '
          'hearts.',
      'Best of consolers, sweet guest of the soul, sweet refreshment. In '
          'labour, rest; in heat, shade; in tears, solace.',
      'Wash what is unclean, water what is dry, heal what is wounded. Bend '
          'what is rigid, warm what is cold, straighten what is crooked. '
          'Amen.',
    ],
    aboutText: 'The Golden Sequence, sung at Mass on Pentecost Sunday.',
  );

  static const Section sectionXVI = Section(
    numeral: 'XVI',
    name: 'Seasonal & Liturgical Prayers',
    subtitle: 'O Antiphons · Stations of the Cross · Regina Caeli',
    needs: <Need>[
      Need(
        name: 'Advent',
        description: 'Waiting through the dark weeks',
        prayers: <Prayer>[oComeEmmanuel],
      ),
      Need(
        name: 'Christmas',
        description: 'At the crib',
        prayers: <Prayer>[atTheCrib, magnificat],
      ),
      Need(
        name: 'Lent',
        description: 'Ashes, fasting and the Cross',
        prayers: <Prayer>[stationsOfTheCross, psalmFiftyOne],
      ),
      Need(
        name: 'Easter',
        description: 'Fifty days of alleluia',
        prayers: <Prayer>[reginaCaeli],
      ),
      Need(
        name: 'Pentecost',
        description: 'The coming of the Spirit',
        prayers: <Prayer>[atPentecost, veniCreator],
      ),
    ],
  );

  static const List<Section> sections = <Section>[
    sectionI,
    sectionII,
    sectionIII,
    sectionIV,
    sectionV,
    sectionVI,
    sectionVII,
    sectionVIII,
    sectionIX,
    sectionX,
    sectionXI,
    sectionXII,
    sectionXIII,
    sectionXIV,
    sectionXV,
    sectionXVI,
  ];
}
