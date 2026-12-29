import '../data/journeys.dart';

/// Lent 2027. Each entry follows the liturgical calendar, so a person who
/// joins late still prays with the Church on the same day.
class LentJourney {
  const LentJourney._();

  static const JourneySource fastingSource = JourneySource(
    reference: <String, String>{
      'en': 'United States Conference of Catholic Bishops: Fast and Abstinence',
    },
    url:
        'https://www.usccb.org/prayer-and-worship/liturgical-year-and-calendar/lent/catholic-information-on-lenten-fast-and-abstinence',
    quote: <String, String>{
      'en': '“Fridays during Lent are obligatory days of abstinence.”',
    },
  );

  static const JourneySource canonSource = JourneySource(
    reference: <String, String>{'en': 'Code of Canon Law 1249–1253'},
    url:
        'https://www.vatican.va/archive/cod-iuris-canonici/eng/documents/cic_lib4-cann1244-1253_en.html',
  );

  static final JourneyDefinition lent = JourneyDefinition(
    id: 'lent',
    title: <String, String>{'en': "40 Days of Lent"},
    summary: <String, String>{
      'en': "A daily reflection and prayer from Ash Wednesday to Easter",
    },
    intro: <String, String>{
      'en':
          "Walk with the Church from Ash Wednesday, 10 February 2027, to Easter Sunday, 28 March 2027. Each day offers a short reflection and prayer, following the Church’s calendar. Sundays are days of rest from Lenten fasting, with a reflection of their own. If you start late or miss a day, join today where the Church is praying. Your first seven days of prayer are free; the rest of the journey is included with Complete.",
    },
    completion: <String, String>{
      'en':
          "You have prayed with the Church through Lent and into the joy of Easter. May the peace of the risen Christ remain with you.",
    },
    reminderBase: 9920,
    reminderCapacity: 40,
    availableFrom: DateTime(2027, 2, 10),
    availableUntil: DateTime(2027, 3, 28),
    offerFrom: DateTime(2027, 2, 3),
    restWeekdays: const <int>{DateTime.sunday},
    calendarBased: true,
    freeDays: 7,
    source: JourneySource(
      reference: <String, String>{'en': "Catechism of the Catholic Church 540"},
      url: "https://www.vatican.va/archive/ENG0015/__P1L.HTM",
      quote: <String, String>{'en': "“forty days of Lent”"},
    ),
    additionalSources: const <JourneySource>[canonSource, fastingSource],
    optionPrompt: <String, String>{'en': "Choose a practice for Lent"},
    options: <JourneyOption>[
      JourneyOption(
        id: 'prayer',
        label: <String, String>{'en': "One prayer each day"},
        prayer: <String, String>{
          'en': "Lord, keep me faithful to our daily time together.",
        },
      ),
      JourneyOption(
        id: 'fasting',
        label: <String, String>{'en': "A small act of self-denial"},
        prayer: <String, String>{
          'en':
              "Lord, receive what I give up today, and free my heart to love you.",
        },
      ),
      JourneyOption(
        id: 'kindness',
        label: <String, String>{'en': "A daily act of kindness"},
        prayer: <String, String>{
          'en': "Lord, help me to show your kindness to someone today.",
        },
      ),
    ],
    days: <JourneyDay>[
      JourneyDay(
        title: <String, String>{'en': "A change of heart"},
        reflection: <String, String>{
          'en':
              "Ashes are a visible sign, but Lent begins within. Before choosing what to give up, ask God which part of your heart needs to turn back to him. Today is Ash Wednesday, a day of fasting and abstinence. Follow the guidance of your bishops; if illness or another valid reason prevents you from fasting, offer another act of penance.",
        },
        prayer: <String, String>{
          'en':
              "Merciful Father, give me a new heart. Receive this small beginning, and lead me closer to you.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 1430",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P4A.HTM",
          quote: <String, String>{'en': "“the conversion of the heart”"},
        ),
        label: <String, String>{'en': "Fasting and abstinence"},
      ),
      JourneyDay(
        title: <String, String>{'en': "Prayer, fasting and giving"},
        reflection: <String, String>{
          'en':
              "The Church offers three practices that belong together: prayer turns us towards God, fasting teaches us self-discipline, and almsgiving opens our hands to others. Choose one modest, realistic way to practise each of them this Lent.",
        },
        prayer: <String, String>{
          'en':
              "Lord, help me to pray faithfully, to live more simply and to share generously. Amen.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 1434",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P4B.HTM",
          quote: <String, String>{'en': "“fasting, prayer, and almsgiving”"},
        ),
      ),
      JourneyDay(
        title: <String, String>{'en': "Remembering the Cross"},
        reflection: <String, String>{
          'en':
              "Fridays recall the death of the Lord. Pray the Stations of the Cross today, at your parish or quietly at home. If you pray alone, pause at a few stations and imagine walking beside Jesus. Consider how much he accepted out of love for us.",
        },
        prayer: <String, String>{
          'en':
              "Jesus, I walk with you on the way of the Cross. Help me to recognise your love and to follow you.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 1674",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P58.HTM",
          quote: <String, String>{'en': "“the stations of the cross”"},
        ),
        label: <String, String>{
          'en': "Friday abstinence · Stations of the Cross",
        },
      ),
      JourneyDay(
        title: <String, String>{'en': "With Mary in trust"},
        reflection: <String, String>{
          'en':
              "When the angel announced that she would bear the Son of God, Mary trusted what God had promised. Saturdays are a fitting time to remember her. Bring God one worry today, and ask for the grace to respond with her willingness.",
        },
        prayer: <String, String>{
          'en':
              "Holy Mary, pray for me. Lord, teach me to trust your promises when I cannot see the way ahead.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 494",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P1K.HTM",
          quote: <String, String>{
            'en': "“with God nothing will be impossible”",
          },
        ),
      ),
      JourneyDay(
        title: <String, String>{'en': "God calls first"},
        reflection: <String, String>{
          'en':
              "You do not have to make yourself perfect before you pray. God is already seeking you, even when you feel distant from him. Your prayer is an answer to his love. Begin by simply being present to him for a moment.",
        },
        prayer: <String, String>{
          'en':
              "Father, thank you for calling me. Here I am; help me to listen and to answer.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 2567",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P90.HTM",
          quote: <String, String>{'en': "“God calls man first.”"},
        ),
      ),
      JourneyDay(
        title: <String, String>{'en': "Making time for God"},
        reflection: <String, String>{
          'en':
              "A quiet moment rarely appears by itself. Choose a regular time and place for prayer, however short, and keep to it even on days when prayer feels dry. Faithfulness matters more than strong feelings.",
        },
        prayer: <String, String>{
          'en':
              "Lord Jesus, I give you this time. When I am distracted or weary, bring my attention back to you.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 2710",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P9M.HTM",
          quote: <String, String>{'en': "“makes time for the Lord”"},
        ),
      ),
      JourneyDay(
        title: <String, String>{'en': "Beginning again"},
        reflection: <String, String>{
          'en':
              "Conversion is a turning of our whole life towards God, sustained by hope in his mercy. If yesterday's good intentions slipped, do not give up. Name what happened honestly, ask for help, and take the next small step.",
        },
        prayer: <String, String>{
          'en':
              "God of mercy, I place my failures in your hands. Give me courage to begin again today.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 1431",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P4A.HTM",
          quote: <String, String>{
            'en': "“a conversion to God with all our heart”",
          },
        ),
      ),
      JourneyDay(
        title: <String, String>{'en': "Listening to Scripture"},
        reflection: <String, String>{
          'en':
              "Open the Gospel and read a few lines slowly. Notice a word that speaks to you, and consider what the Lord may be asking of you. There is no need to read a long passage; a little, received with attention, can stay with you all day.",
        },
        prayer: <String, String>{
          'en':
              "Holy Spirit, open my mind and heart as I listen to your word. Show me how to live it today.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 2705",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P9L.HTM",
          quote: <String, String>{'en': "“Meditation is above all a quest.”"},
        ),
      ),
      JourneyDay(
        title: <String, String>{'en': "Carrying the daily cross"},
        reflection: <String, String>{
          'en':
              "Following Jesus often means accepting the ordinary difficulties of a day with patience. As you pray the Stations, think of the people who carry heavy burdens unseen. Offer them a prayer, and look for a practical way to lighten someone's load.",
        },
        prayer: <String, String>{
          'en':
              "Christ my Saviour, through your Cross strengthen me in my daily trials, and make me gentle towards those who suffer.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 1435",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P4B.HTM",
          quote: <String, String>{'en': "“Taking up one's cross each day”"},
        ),
        label: <String, String>{
          'en': "Friday abstinence · Stations of the Cross",
        },
      ),
      JourneyDay(
        title: <String, String>{'en': "The gift of forgiveness"},
        reflection: <String, String>{
          'en':
              "In the sacrament of Reconciliation, God restores us to his grace and friendship. If you have been putting off confession, find out when your parish offers it. Come to God truthfully, trusting that he wants to forgive.",
        },
        prayer: <String, String>{
          'en':
              "Father of mercies, I am sorry for my sins. Help me to return to you and to receive your forgiveness.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 1468",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P4F.HTM",
          quote: <String, String>{'en': "“restoring us to God's grace”"},
        ),
      ),
      JourneyDay(
        title: <String, String>{'en': "Looking inward with hope"},
        reflection: <String, String>{
          'en':
              "Before confession or at the end of the day, review your actions in the light of God's word. Thank him for what was good, and acknowledge where you hurt others or turned away from him. This is an honest meeting with a loving Father, not an exercise in self-condemnation.",
        },
        prayer: <String, String>{
          'en':
              "Lord, let your light show me the truth about myself. Give me sincere sorrow and a willing heart.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 1454",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P4D.HTM",
          quote: <String, String>{'en': "“an examination of conscience”"},
        ),
      ),
      JourneyDay(
        title: <String, String>{'en': "Contrition and a new resolve"},
        reflection: <String, String>{
          'en':
              "Being sorry includes wanting to change. Think of one habit that draws you away from love, and decide on one concrete response the next time it arises. God's grace will help you keep that resolve.",
        },
        prayer: <String, String>{
          'en':
              "Jesus, turn my sorrow into change. When temptation comes, remind me of your presence.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 1451",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P4D.HTM",
          quote: <String, String>{'en': "“the resolution not to sin again”"},
        ),
      ),
      JourneyDay(
        title: <String, String>{'en': "The strength of grace"},
        reflection: <String, String>{
          'en':
              "We cannot earn God's love by our Lenten efforts. Grace is his free gift, and it is what enables us to respond to him. Let this free you from comparing your progress with anyone else's.",
        },
        prayer: <String, String>{
          'en':
              "Father, everything good in me comes from you. Thank you for your grace; help me to cooperate with it.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 1996",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P6Z.HTM",
          quote: <String, String>{'en': "“free and undeserved help”"},
        ),
      ),
      JourneyDay(
        title: <String, String>{'en': "Tempering our desires"},
        reflection: <String, String>{
          'en':
              "Good things can take up more room in our lives than they should. Notice what you reach for automatically, whether food, shopping or your phone. Practising a little restraint today can make more room for God and for other people.",
        },
        prayer: <String, String>{
          'en':
              "Lord, free me from whatever controls my attention. Teach me to use your gifts with balance and gratitude.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 1809",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P65.HTM",
          quote: <String, String>{
            'en': "“provides balance in the use of created goods”",
          },
        ),
      ),
      JourneyDay(
        title: <String, String>{'en': "Standing with the suffering"},
        reflection: <String, String>{
          'en':
              "Christ took on our suffering and united himself to every person. During today's Stations of the Cross, remember those who are ill, lonely or afraid. A visit, a call or a message can show them that they are not alone.",
        },
        prayer: <String, String>{
          'en':
              "Jesus, you are close to all who suffer. Comfort them, and use me to bring them your care.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 618",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P1O.HTM",
          quote: <String, String>{'en': "“united himself to every man”"},
        ),
        label: <String, String>{
          'en': "Friday abstinence · Stations of the Cross",
        },
      ),
      JourneyDay(
        title: <String, String>{'en': "Remembering Baptism"},
        reflection: <String, String>{
          'en':
              "Lent prepares the Church for Easter, when many people will be baptised. Recall your own Baptism, through which you became a child of God and a member of his Church. Pray today for those preparing to receive the sacraments at Easter.",
        },
        prayer: <String, String>{
          'en':
              "Father, thank you for the gift of new life. Bless all who are preparing for Baptism this Easter.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 1213",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P3G.HTM",
          quote: <String, String>{
            'en': "“the basis of the whole Christian life”",
          },
        ),
      ),
      JourneyDay(
        title: <String, String>{'en': "A light for the world"},
        reflection: <String, String>{
          'en':
              "Baptism has long been called enlightenment, because through it we receive the light of Christ. Consider one place in your ordinary routine where someone could use encouragement. A kind word or an honest action can reflect that light.",
        },
        prayer: <String, String>{
          'en':
              "Lord Jesus, light of the world, let me live as your child and share your goodness with others.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 1216",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P3H.HTM",
          quote: <String, String>{'en': "“the true light”"},
        ),
      ),
      JourneyDay(
        title: <String, String>{'en': "Hunger and almsgiving"},
        reflection: <String, String>{
          'en':
              "When we ask God for daily bread, we ask for everyone, not only ourselves. The hunger of others calls Christians to respond. Set aside something today for a person in need or for a charity that helps them, according to your means.",
        },
        prayer: <String, String>{
          'en':
              "Father, give daily bread to all your children. Make me attentive and generous to those who have too little.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 2831",
          },
          url: "https://www.vatican.va/archive/ENG0015/__PAA.HTM",
          quote: <String, String>{
            'en': "“those who hunger because they lack bread”",
          },
        ),
      ),
      JourneyDay(
        title: <String, String>{'en': "Works of mercy"},
        reflection: <String, String>{
          'en':
              "Mercy takes concrete forms, both for the body and for the spirit. Feeding someone who is hungry, visiting a sick person, comforting a grieving friend and forgiving an insult are all works of mercy. Pick one that is within your reach today.",
        },
        prayer: <String, String>{
          'en':
              "Merciful Lord, show me the needs around me, and give me the willingness to help.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 2447",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P8F.HTM",
          quote: <String, String>{'en': "“feeding the hungry”"},
        ),
      ),
      JourneyDay(
        title: <String, String>{'en': "Faith when I feel weak"},
        reflection: <String, String>{
          'en':
              "Faith is entrusting ourselves to God because he is truthful. If you are carrying doubts or questions, do not hide them from him. Bring them into prayer and speak with someone whose faith you trust.",
        },
        prayer: <String, String>{
          'en':
              "Lord, strengthen my faith and keep me close to you, even when I have questions.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 1814",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P66.HTM",
          quote: <String, String>{'en': "“Faith is the theological virtue”"},
        ),
      ),
      JourneyDay(
        title: <String, String>{'en': "His love to the end"},
        reflection: <String, String>{
          'en':
              "Jesus knew and loved each of us when he gave his life. Pray the Stations of the Cross slowly today, allowing that personal love to sink in. You may also pray for someone from whom you feel distant.",
        },
        prayer: <String, String>{
          'en':
              "Jesus, you gave yourself for me. Draw me into your love, and teach me to love as you love.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 616",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P1O.HTM",
          quote: <String, String>{'en': "“He knew and loved us all”"},
        ),
        label: <String, String>{
          'en': "Friday abstinence · Stations of the Cross",
        },
      ),
      JourneyDay(
        title: <String, String>{'en': "Hope beyond our strength"},
        reflection: <String, String>{
          'en':
              "Christian hope rests on Christ's promises and on the help of the Holy Spirit. It does not depend on everything going as we planned. If you feel discouraged halfway through Lent, remember that God continues to work in you.",
        },
        prayer: <String, String>{
          'en':
              "God of hope, when my own strength runs out, hold me in your promises. Amen.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 1817",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P66.HTM",
          quote: <String, String>{'en': "“relying not on our own strength”"},
        ),
      ),
      JourneyDay(
        title: <String, String>{'en': "Giving thanks"},
        reflection: <String, String>{
          'en':
              "Gratitude recognises that life is received as a gift. At the end of this week, name three things for which you are thankful, including small or ordinary ones. Let thanksgiving shape the way you come to Mass.",
        },
        prayer: <String, String>{
          'en':
              "Father, thank you for the gifts I notice and for those I overlook. Make my heart grateful.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 2637",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P99.HTM",
          quote: <String, String>{'en': "“Thanksgiving”"},
        ),
      ),
      JourneyDay(
        title: <String, String>{'en': "Forgiving others"},
        reflection: <String, String>{
          'en':
              "The Lord's Prayer joins our request for forgiveness to our willingness to forgive others. Forgiveness can take time, especially when a wound is deep. Ask God to help you begin, even if all you can do today is pray for the desire to forgive.",
        },
        prayer: <String, String>{
          'en':
              "Father, forgive me as I learn to forgive others. Heal the hurts I carry, and free me from resentment.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 2845",
          },
          url: "https://www.vatican.va/archive/ENG0015/__PAB.HTM",
          quote: <String, String>{'en': "“There is no limit or measure”"},
        ),
      ),
      JourneyDay(
        title: <String, String>{'en': "Peace in my heart"},
        reflection: <String, String>{
          'en':
              "Jesus calls us to peace of heart and warns against anger that feeds hatred. When irritation rises today, pause before speaking. A short prayer can help you answer calmly rather than wound someone further.",
        },
        prayer: <String, String>{
          'en':
              "Prince of Peace, calm the anger within me. Guard my words and make me an instrument of your peace.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 2302",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P81.HTM",
          quote: <String, String>{'en': "“peace of heart”"},
        ),
      ),
      JourneyDay(
        title: <String, String>{'en': "Speaking the truth in love"},
        reflection: <String, String>{
          'en':
              "Our words can damage another person's good name, even in casual conversation. Today, avoid gossip and refuse to repeat a story that could harm someone. If an opportunity arises, say something good about a person who is absent.",
        },
        prayer: <String, String>{
          'en':
              "Lord, purify my speech. Help me to speak truthfully and to protect the dignity of others.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 2479",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P8K.HTM",
          quote: <String, String>{'en': "“destroy the reputation”"},
        ),
      ),
      JourneyDay(
        title: <String, String>{'en': "With Mary beneath the Cross"},
        reflection: <String, String>{
          'en':
              "Mary remained with Jesus at the foot of the Cross. As you pray the Stations, remember her faithful presence. Sometimes we cannot remove another person's pain, but we can stay beside them and pray.",
        },
        prayer: <String, String>{
          'en':
              "Holy Mary, you stood beside your Son in his Passion. Teach me to remain faithful to those who are suffering.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 969",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P2C.HTM",
          quote: <String, String>{'en': "“beneath the cross”"},
        ),
        label: <String, String>{
          'en': "Friday abstinence · Stations of the Cross",
        },
      ),
      JourneyDay(
        title: <String, String>{'en': "The example of the saints"},
        reflection: <String, String>{
          'en':
              "The saints went before us and continue to pray for the Church. Their lives show that holiness is possible in many different circumstances. Ask the intercession of a saint whose example encourages you, and imitate one small virtue of theirs.",
        },
        prayer: <String, String>{
          'en':
              "Father, thank you for the witness of your saints. Through their prayers, help me to follow Christ each day.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 2683",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P9H.HTM",
          quote: <String, String>{'en': "“The witnesses who have preceded us”"},
        ),
      ),
      JourneyDay(
        title: <String, String>{'en': "Love made practical"},
        reflection: <String, String>{
          'en':
              "Charity is loving God above everything and loving our neighbour for his sake. This love is often expressed in unnoticed tasks done at home or at work. Offer today's ordinary duties to God, and do them with care.",
        },
        prayer: <String, String>{
          'en':
              "Lord, let everything I do today, even the smallest task, be done out of love for you and for others.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 1822",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P66.HTM",
          quote: <String, String>{'en': "“love God above all things”"},
        ),
      ),
      JourneyDay(
        title: <String, String>{'en': "Loving those who are difficult"},
        reflection: <String, String>{
          'en':
              "Jesus asks us to love even our enemies and to be a neighbour to those far from us. Think of someone you find difficult to be around. Pray for that person by name, without needing to pretend that the difficulty does not exist.",
        },
        prayer: <String, String>{
          'en':
              "Jesus, you loved us while we were still far from you. Enlarge my heart to include those I struggle to love.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 1825",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P66.HTM",
          quote: <String, String>{'en': "“even our enemies”"},
        ),
      ),
      JourneyDay(
        title: <String, String>{'en': "Courage to persevere"},
        reflection: <String, String>{
          'en':
              "Fortitude helps us remain steady when doing good is hard. The coming days lead towards Holy Week. Ask for perseverance, not only to finish Lent, but to keep the habits of prayer and charity that have begun to grow.",
        },
        prayer: <String, String>{
          'en':
              "Lord God, give me courage and perseverance. Keep me faithful on the road to Easter and beyond.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 1808",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P65.HTM",
          quote: <String, String>{'en': "“firmness in difficulties”"},
        ),
      ),
      JourneyDay(
        title: <String, String>{'en': "Praying for others"},
        reflection: <String, String>{
          'en':
              "Intercession means bringing other people before God. No one is beyond the reach of this prayer. Take a moment to pray for your family, your parish, those preparing for Baptism, and anyone who has no one to pray for them.",
        },
        prayer: <String, String>{
          'en':
              "Father, I entrust to you everyone I love and everyone in need. Let your mercy reach them.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 2635",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P98.HTM",
          quote: <String, String>{'en': "“asking on behalf of another”"},
        ),
      ),
      JourneyDay(
        title: <String, String>{'en': "The faithful service of Saint Joseph"},
        reflection: <String, String>{
          'en':
              "Today the Church celebrates the Solemnity of Saint Joseph, who cared for Jesus and Mary. Because a solemnity falls on this Friday, the general obligation of Friday abstinence does not apply. Learn from Joseph's quiet and faithful service. You may still choose to pray the Stations of the Cross.",
        },
        prayer: <String, String>{
          'en':
              "Saint Joseph, guardian of the Holy Family, pray for us. Lord, make me faithful in the care of those entrusted to me.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 532",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P1L.HTM",
          quote: <String, String>{
            'en': "“Jesus' obedience to his mother and legal father”",
          },
        ),
        label: <String, String>{'en': "Solemnity of Saint Joseph"},
      ),
      JourneyDay(
        title: <String, String>{'en': "Preparing to welcome the King"},
        reflection: <String, String>{
          'en':
              "On the eve of Holy Week, remember that Jesus went to Jerusalem knowing the suffering that awaited him. He invites us to follow him there. Set aside some time this coming week for the liturgies of your parish, as far as you are able.",
        },
        prayer: <String, String>{
          'en':
              "Lord Jesus, you go before me on the road to Jerusalem. Give me a steadfast heart to follow you this Holy Week.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 554",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P1L.HTM",
          quote: <String, String>{'en': "“must go to Jerusalem”"},
        ),
      ),
      JourneyDay(
        title: <String, String>{'en': "Following the humble King"},
        reflection: <String, String>{
          'en':
              "Holy Week begins after the crowds welcomed Jesus into Jerusalem. Throughout his life he showed us humility. As this week unfolds, notice where you seek recognition or control, and choose one opportunity to serve without being noticed.",
        },
        prayer: <String, String>{
          'en':
              "Humble Jesus, free me from pride. Help me to welcome you and to serve others as you have served us.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 520",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P1L.HTM",
          quote: <String, String>{'en': "“In humbling himself”"},
        ),
        label: <String, String>{'en': "Holy Week"},
      ),
      JourneyDay(
        title: <String, String>{'en': "Remaining faithful"},
        reflection: <String, String>{
          'en':
              "Jesus prayed in Gethsemane in deep anguish, entrusting himself to the Father. Holy Week reminds us that even close disciples struggled to stay faithful. When you face fear or trouble, bring your honest feelings to God and remain with him in prayer.",
        },
        prayer: <String, String>{
          'en':
              "Father, in moments of anguish I place myself in your hands. Help me to trust your will.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 612",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P1O.HTM",
          quote: <String, String>{'en': "“in his agony in the garden”"},
        ),
        label: <String, String>{'en': "Holy Week"},
      ),
      JourneyDay(
        title: <String, String>{'en': "God's initiative of love"},
        reflection: <String, String>{
          'en':
              "Our salvation begins with God's love. Today, spend a few minutes before a crucifix or simply sit in silence, and consider what it means that Christ died to reconcile us with the Father. If you wish to celebrate the Triduum with a free conscience, this is a good time to seek the sacrament of Reconciliation.",
        },
        prayer: <String, String>{
          'en':
              "Father, thank you for loving me first. Reconcile me to yourself, and teach me to forgive.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 620",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P1O.HTM",
          quote: <String, String>{
            'en': "“Our salvation flows from God's initiative of love”",
          },
        ),
        label: <String, String>{'en': "Holy Week"},
      ),
      JourneyDay(
        title: <String, String>{'en': "The supper and the washing of feet"},
        reflection: <String, String>{
          'en':
              "On the night before he died, Jesus washed the feet of his disciples and gave himself to them at the Last Supper. This evening begins the Paschal Triduum. Join the Mass of the Lord's Supper if you can, and spend some time in prayer with Jesus afterwards.",
        },
        prayer: <String, String>{
          'en':
              "Lord Jesus, you gave yourself to us in the Eucharist and served your disciples. Make me humble, and deepen my love for you.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 1337",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P3Z.HTM",
          quote: <String, String>{'en': "“he washed their feet”"},
        ),
        label: <String, String>{'en': "Holy Week"},
      ),
      JourneyDay(
        title: <String, String>{'en': "Good Friday: at the foot of the Cross"},
        reflection: <String, String>{
          'en':
              "Today the Church keeps the memorial of the Lord's Passion and death. It is a day of fasting and abstinence; observe it according to the guidance of your bishops and your health. Pray the Stations of the Cross, and if possible join the celebration of the Lord's Passion.",
        },
        prayer: <String, String>{
          'en':
              "Lord Jesus Christ, you died on the Cross for our salvation. Have mercy on me and on the whole world.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 616",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P1O.HTM",
          quote: <String, String>{'en': "“the love of Christ”"},
        ),
        label: <String, String>{
          'en': "Holy Week · Fasting and abstinence · Stations of the Cross",
        },
      ),
      JourneyDay(
        title: <String, String>{'en': "Holy Saturday: waiting in silence"},
        reflection: <String, String>{
          'en':
              "On Holy Saturday the Church keeps watch beside the tomb of Christ. It is a day for silence and hopeful waiting. This evening the Easter Vigil celebrates the passage from darkness to light. Carry whatever grief or uncertainty you hold into that hope.",
        },
        prayer: <String, String>{
          'en':
              "Lord Jesus, even in silence and darkness I trust you. Prepare my heart for the joy of your Resurrection.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 625",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P1P.HTM",
          quote: <String, String>{'en': "“Christ's stay in the tomb”"},
        ),
        label: <String, String>{'en': "Holy Week"},
      ),
    ],
    restDays: <JourneyDay>[
      JourneyDay(
        title: <String, String>{'en': "The first Sunday of Lent"},
        reflection: <String, String>{
          'en':
              "Sunday celebrates the Lord's Resurrection, and Sundays in Lent are not days of Lenten fasting. Rest from the rhythm of your weekday penances, go to Mass, and give thanks.",
        },
        prayer: <String, String>{
          'en':
              "Risen Lord, fill this Sunday with your joy. Renew my strength for the week ahead.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 2177",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P7O.HTM",
          quote: <String, String>{'en': "“Sunday is the day”"},
        ),
        label: <String, String>{'en': "Sunday rest"},
      ),
      JourneyDay(
        title: <String, String>{'en': "Listen to him"},
        reflection: <String, String>{
          'en':
              "Sunday is a day to gather with the Church and listen to God's word. At the Transfiguration, the disciples saw the glory of Christ, which prepared them for the way of the Cross. Rest today in his presence.",
        },
        prayer: <String, String>{
          'en':
              "Father, help me to listen to your beloved Son and to rejoice in him today.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 555",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P1L.HTM",
          quote: <String, String>{'en': "“Jesus discloses his divine glory”"},
        ),
        label: <String, String>{'en': "Sunday rest"},
      ),
      JourneyDay(
        title: <String, String>{'en': "United in the Eucharist"},
        reflection: <String, String>{
          'en':
              "Today is Sunday, the Lord's Day. Rest in God's presence and remember that every week the Eucharist renews the Church's life. Share a meal or some time with others if you can.",
        },
        prayer: <String, String>{
          'en':
              "Lord, thank you for the rest and fellowship of this day. Refresh everyone who is weary.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 1396",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P42.HTM",
          quote: <String, String>{'en': "“the Eucharist makes the Church.”"},
        ),
        label: <String, String>{'en': "Sunday rest"},
      ),
      JourneyDay(
        title: <String, String>{'en': "Rejoice on the Lord's Day"},
        reflection: <String, String>{
          'en':
              "This is the Fourth Sunday of Lent, Laetare Sunday, when the Church's joy becomes more visible as Easter draws nearer. Rest today and rejoice in the mercy you have received.",
        },
        prayer: <String, String>{
          'en':
              "Lord Jesus, thank you for drawing me close to you. Let your joy grow in me.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 1391",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P42.HTM",
          quote: <String, String>{
            'en': "“an intimate union with Christ Jesus”",
          },
        ),
        label: <String, String>{'en': "Sunday rest"},
      ),
      JourneyDay(
        title: <String, String>{'en': "New life approaching"},
        reflection: <String, String>{
          'en':
              "Each Sunday points towards Easter. Today, pause and give thanks for the new life Christ offers. Rest without abandoning your trust in God; tomorrow you can take up your Lenten practices again.",
        },
        prayer: <String, String>{
          'en':
              "Risen Christ, lead me into new life. Bless my rest and the people with whom I share this day.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 654",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P1S.HTM",
          quote: <String, String>{
            'en': "“he opens for us the way to a new life”",
          },
        ),
        label: <String, String>{'en': "Sunday rest"},
      ),
      JourneyDay(
        title: <String, String>{'en': "Palm Sunday"},
        reflection: <String, String>{
          'en':
              "Palm Sunday opens Holy Week. The Church remembers Jesus entering Jerusalem as the humble King, and then listens to the account of his Passion. Welcome him today and prepare to walk with him through the days ahead.",
        },
        prayer: <String, String>{
          'en':
              "Hosanna, Lord Jesus! Enter my heart as my King, and keep me near you throughout this Holy Week.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 560",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P1L.HTM",
          quote: <String, String>{'en': "“on Palm Sunday”"},
        ),
        label: <String, String>{'en': "Holy Week · Palm Sunday"},
      ),
      JourneyDay(
        title: <String, String>{'en': "Easter Sunday"},
        reflection: <String, String>{
          'en':
              "Christ is risen! Easter is the greatest feast of the Church's year. Celebrate with joy, and carry into the coming weeks the prayer, simplicity and love you have practised during Lent.",
        },
        prayer: <String, String>{
          'en':
              "Risen Lord, thank you for conquering sin and death. Fill me with Easter joy and help me to live as a witness to your new life.",
        },
        source: JourneySource(
          reference: <String, String>{
            'en': "Catechism of the Catholic Church 638",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P1S.HTM",
          quote: <String, String>{
            'en':
                "“The Resurrection of Jesus is the crowning truth of our faith”",
          },
        ),
        label: <String, String>{'en': "Easter Sunday"},
      ),
    ],
  );
}
