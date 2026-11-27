import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from _litany import KYRIE, MERCY, TRINITY, LANGS
J = {'es': 'Jesús', 'fr': 'Jésus', 'pt': 'Jesus', 'it': 'Gesù'}
HEAR = {'es': ('óyenos', 'escúchanos'), 'fr': ('écoutez-nous', 'exaucez-nous'), 'pt': ('ouvi-nos', 'atendei-nos'), 'it': ('ascoltaci', 'esaudiscici')}
INV = {
'es': ['Hijo de Dios vivo', 'esplendor del Padre', 'pureza de la luz eterna', 'Rey de la gloria', 'sol de justicia', 'Hijo de la Virgen María', 'amable', 'admirable', 'Dios fuerte', 'Padre del siglo futuro', 'Ángel del gran consejo', 'poderosísimo', 'pacientísimo', 'obedientísimo', 'manso y humilde de corazón', 'amante de la castidad', 'amador nuestro', 'Dios de paz', 'autor de la vida', 'modelo de virtudes', 'celoso de las almas', 'Dios nuestro', 'refugio nuestro', 'padre de los pobres', 'tesoro de los fieles', 'buen Pastor', 'luz verdadera', 'sabiduría eterna', 'bondad infinita', 'camino y vida nuestra', 'alegría de los ángeles', 'Rey de los patriarcas', 'Maestro de los apóstoles', 'Doctor de los evangelistas', 'fortaleza de los mártires', 'luz de los confesores', 'pureza de las vírgenes', 'corona de todos los santos'],
'fr': ['Fils du Dieu vivant', 'splendeur du Père', 'éclat de la lumière éternelle', 'Roi de gloire', 'soleil de justice', 'Fils de la Vierge Marie', 'aimable', 'admirable', 'Dieu fort', 'Père du siècle à venir', 'Ange du grand conseil', 'très puissant', 'très patient', 'très obéissant', 'doux et humble de cœur', 'ami de la chasteté', 'qui nous aimez', 'Dieu de paix', 'auteur de la vie', 'modèle des vertus', 'zélateur des âmes', 'notre Dieu', 'notre refuge', 'Père des pauvres', 'trésor des fidèles', 'bon Pasteur', 'vraie lumière', 'sagesse éternelle', 'bonté infinie', 'notre voie et notre vie', 'joie des anges', 'Roi des patriarches', 'Maître des apôtres', 'Docteur des évangélistes', 'force des martyrs', 'lumière des confesseurs', 'pureté des vierges', 'couronne de tous les saints'],
'pt': ['Filho de Deus vivo', 'esplendor do Pai', 'pureza da luz eterna', 'Rei da glória', 'sol de justiça', 'Filho da Virgem Maria', 'amável', 'admirável', 'Deus forte', 'Pai do século futuro', 'Anjo do grande conselho', 'poderosíssimo', 'pacientíssimo', 'obedientíssimo', 'manso e humilde de coração', 'amante da castidade', 'amador nosso', 'Deus da paz', 'autor da vida', 'modelo das virtudes', 'zelador das almas', 'nosso Deus', 'nosso refúgio', 'pai dos pobres', 'tesouro dos fiéis', 'bom Pastor', 'luz verdadeira', 'sabedoria eterna', 'bondade infinita', 'nosso caminho e nossa vida', 'alegria dos anjos', 'Rei dos patriarcas', 'Mestre dos apóstolos', 'Doutor dos evangelistas', 'fortaleza dos mártires', 'luz dos confessores', 'pureza das virgens', 'coroa de todos os santos'],
'it': ['Figlio del Dio vivente', 'splendore del Padre', 'candore della luce eterna', 'Re della gloria', 'sole di giustizia', 'Figlio della Vergine Maria', 'amabile', 'ammirabile', 'Dio forte', 'Padre del secolo futuro', 'Angelo del grande consiglio', 'potentissimo', 'pazientissimo', 'obbedientissimo', 'mite e umile di cuore', 'amante della castità', 'che ci ami', 'Dio della pace', 'autore della vita', 'modello delle virtù', 'zelante delle anime', 'nostro Dio', 'nostro rifugio', 'padre dei poveri', 'tesoro dei fedeli', 'buon Pastore', 'vera luce', 'sapienza eterna', 'bontà infinita', 'nostra via e nostra vita', 'gioia degli angeli', 'Re dei patriarchi', 'Maestro degli apostoli', 'Dottore degli evangelisti', 'fortezza dei martiri', 'luce dei confessori', 'purezza delle vergini', 'corona di tutti i santi'],
}
# (be merciful, spare us, hear us, deliver us, have mercy on us O Jesus)
R = {
'es': ('Sénos propicio', 'perdónanos, Jesús', 'escúchanos, Jesús', 'líbranos, Jesús', 'ten piedad de nosotros, Jesús'),
'fr': ('Soyez-nous propice', 'pardonnez-nous, Jésus', 'exaucez-nous, Jésus', 'délivrez-nous, Jésus', 'ayez pitié de nous, Jésus'),
'pt': ('Sede-nos propício', 'perdoai-nos, Jesus', 'ouvi-nos, Jesus', 'livrai-nos, Jesus', 'tende piedade de nós, Jesus'),
'it': ('Siici propizio', 'perdonaci, o Gesù', 'esaudiscici, o Gesù', 'liberaci, o Gesù', 'abbi pietà di noi, o Gesù'),
}
FROM = {
'es': ['De todo mal', 'De todo pecado', 'De tu ira', 'De las asechanzas del demonio', 'Del espíritu de impureza', 'De la muerte eterna', 'Del menosprecio de tus inspiraciones'],
'fr': ['De tout mal', 'De tout péché', 'De votre colère', 'Des embûches du démon', 'De l’esprit d’impureté', 'De la mort éternelle', 'Du mépris de vos inspirations'],
'pt': ['De todo o mal', 'De todo o pecado', 'Da vossa ira', 'Das ciladas do demónio', 'Do espírito de impureza', 'Da morte eterna', 'Do desprezo das vossas inspirações'],
'it': ['Da ogni male', 'Da ogni peccato', 'Dalla tua ira', 'Dalle insidie del demonio', 'Dallo spirito di impurità', 'Dalla morte eterna', 'Dal disprezzo delle tue ispirazioni'],
}
BY = {
'es': ['Por el misterio de tu santa encarnación', 'Por tu natividad', 'Por tu infancia', 'Por tu divinísima vida', 'Por tus trabajos', 'Por tu agonía y pasión', 'Por tu cruz y desamparo', 'Por tus angustias', 'Por tu muerte y sepultura', 'Por tu resurrección', 'Por tu ascensión', 'Por tus gozos', 'Por tu gloria'],
'fr': ['Par le mystère de votre sainte incarnation', 'Par votre nativité', 'Par votre enfance', 'Par votre vie toute divine', 'Par vos travaux', 'Par votre agonie et votre passion', 'Par votre croix et votre abandon', 'Par vos langueurs', 'Par votre mort et votre sépulture', 'Par votre résurrection', 'Par votre ascension', 'Par vos joies', 'Par votre gloire'],
'pt': ['Pelo mistério da vossa santa encarnação', 'Pela vossa natividade', 'Pela vossa infância', 'Pela vossa diviníssima vida', 'Pelos vossos trabalhos', 'Pela vossa agonia e paixão', 'Pela vossa cruz e desamparo', 'Pelos vossos sofrimentos', 'Pela vossa morte e sepultura', 'Pela vossa ressurreição', 'Pela vossa ascensão', 'Pelas vossas alegrias', 'Pela vossa glória'],
'it': ['Per il mistero della tua santa incarnazione', 'Per la tua natività', 'Per la tua infanzia', 'Per la tua divinissima vita', 'Per le tue fatiche', 'Per la tua agonia e passione', 'Per la tua croce e il tuo abbandono', 'Per le tue sofferenze', 'Per la tua morte e sepoltura', 'Per la tua risurrezione', 'Per la tua ascensione', 'Per le tue gioie', 'Per la tua gloria'],
}
AGNUS = {'es': 'Cordero de Dios, que quitas el pecado del mundo', 'fr': 'Agneau de Dieu, qui effacez les péchés du monde', 'pt': 'Cordeiro de Deus, que tirais os pecados do mundo', 'it': 'Agnello di Dio, che togli i peccati del mondo'}
PRAYER = {
'es': ('Oremos', ['Señor Jesucristo, que dijiste: «Pedid y recibiréis, buscad y hallaréis, llamad y se os abrirá», atiende con bondad nuestra súplica y concédenos el don divino de tu caridad, para que te amemos siempre con todo el corazón y nunca cesemos de alabarte.', 'Haz, Señor, que tengamos siempre temor y amor a tu santo Nombre, pues nunca dejas de gobernar a los que estableces firmemente en tu amor. Tú que vives y reinas por los siglos de los siglos. Amén.']),
'fr': ('Prions', ['Seigneur Jésus-Christ, qui avez dit : « Demandez et vous recevrez, cherchez et vous trouverez, frappez et l’on vous ouvrira », écoutez avec bonté notre prière et accordez-nous le don divin de votre charité, afin que nous vous aimions toujours de tout notre cœur et que nous ne cessions jamais de vous louer.', 'Faites, Seigneur, que nous ayons toujours la crainte et l’amour de votre saint Nom, car vous ne cessez jamais de gouverner ceux que vous établissez solidement dans votre amour. Vous qui vivez et régnez pour les siècles des siècles. Amen.']),
'pt': ('Oremos', ['Senhor Jesus Cristo, que dissestes: «Pedi e recebereis, buscai e encontrareis, batei e abrir-se-vos-á», atendei com bondade a nossa súplica e concedei-nos o dom divino da vossa caridade, para que vos amemos sempre de todo o coração e nunca cessemos de vos louvar.', 'Fazei, Senhor, que tenhamos sempre temor e amor ao vosso santo Nome, pois nunca deixais de governar aqueles que firmemente estabeleceis no vosso amor. Vós que viveis e reinais por todos os séculos dos séculos. Ámen.']),
'it': ('Preghiamo', ['Signore Gesù Cristo, che hai detto: «Chiedete e vi sarà dato, cercate e troverete, bussate e vi sarà aperto», ascolta benigno la nostra supplica e donaci il dono divino della tua carità, perché ti amiamo sempre con tutto il cuore e non cessiamo mai di lodarti.', 'Fa’, o Signore, che abbiamo sempre timore e amore del tuo santo Nome, perché tu non cessi mai di guidare quelli che stabilisci saldamente nel tuo amore. Tu che vivi e regni nei secoli dei secoli. Amen.']),
}
TITLE = {'es': 'Letanías del Santo Nombre de Jesús', 'fr': 'Litanies du saint Nom de Jésus', 'pt': 'Ladainha do Santíssimo Nome de Jesus', 'it': 'Litanie del Santissimo Nome di Gesù'}
NOTE = {
'es': 'Donde una línea no tiene respuesta, se repite la última («ten piedad de nosotros» o «líbranos, Jesús»).',
'fr': 'Quand une ligne n’a pas de réponse, on reprend la dernière (« ayez pitié de nous » ou « délivrez-nous, Jésus »).',
'pt': 'Onde uma linha não tem resposta, repete-se a última («tende piedade de nós» ou «livrai-nos, Jesus»).',
'it': 'Dove una riga non ha risposta, si ripete l’ultima («abbi pietà di noi» o «liberaci, o Gesù»).',
}
def cap(s): return s[0].upper() + s[1:]
T = {}
for l in LANGS:
    j, m, inv = J[l], MERCY[l], INV[l]
    assert len(inv) == 38 and len(FROM[l]) == 7 and len(BY[l]) == 13
    prop, spare, hear, deliver, mercyj = R[l]
    p = KYRIE[l] + [f'{j}, {HEAR[l][0]}.', f'{j}, {HEAR[l][1]}.']
    p += [f'{t},\n{m}.' for t in TRINITY[l]]
    p += [f'{j}, {x},' for x in inv[:21]]
    p.append(f'{j}, {inv[21]},\n{m}.')
    p += [f'{j}, {x},' for x in inv[22:37]]
    p.append(f'{j}, {inv[37]},\n{prop[0].lower() + prop[1:]},\n{spare}!')
    p.append(f'{prop},\n{hear}!')
    p += [f'{x}, {cap(deliver)}!' for x in FROM[l][:4]]
    p.append(f'{FROM[l][4]},\n{deliver}!')
    p += [f'{x},' for x in FROM[l][5:]] + [f'{x},' for x in BY[l]]
    p += [f'{AGNUS[l]},\n{r}!' for r in (spare, hear, mercyj)]
    p.append(f'{j}, {HEAR[l][0]}. {j}, {HEAR[l][1]}.')
    assert len(p) == 72, len(p)
    if l == 'es': p = [x.replace('!', '.') for x in p]  # no bare closing ! in Spanish
    h, pr = PRAYER[l]
    T[l] = {'title': TITLE[l], 'note': NOTE[l], 'sections': [('', p), (h, pr)]}
