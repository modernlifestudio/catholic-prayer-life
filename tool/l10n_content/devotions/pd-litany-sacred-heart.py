import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from _litany import KYRIE, MERCY, TRINITY, LANGS
HEART = {'es': 'Corazón de Jesús', 'fr': 'Cœur de Jésus', 'pt': 'Coração de Jesus', 'it': 'Cuore di Gesù'}
HEAR = {'es': ['Cristo, óyenos.', 'Cristo, escúchanos.'], 'fr': ['Jésus-Christ, écoutez-nous.', 'Jésus-Christ, exaucez-nous.'],
        'pt': ['Cristo, ouvi-nos.', 'Cristo, atendei-nos.'], 'it': ['Cristo, ascoltaci.', 'Cristo, esaudiscici.']}
INV = {
'es': ['Hijo del Padre eterno', 'formado por el Espíritu Santo en el seno de la Virgen Madre', 'unido sustancialmente al Verbo de Dios', 'de majestad infinita', 'templo santo de Dios', 'tabernáculo del Altísimo', 'casa de Dios y puerta del cielo', 'horno ardiente de caridad', 'santuario de la justicia y del amor', 'lleno de bondad y de amor', 'abismo de todas las virtudes', 'digno de toda alabanza', 'rey y centro de todos los corazones', 'en quien se hallan todos los tesoros de la sabiduría y de la ciencia', 'en quien habita toda la plenitud de la divinidad', 'en quien el Padre se complace', 'de cuya plenitud todos hemos recibido', 'deseado de los collados eternos', 'paciente y lleno de misericordia', 'generoso para todos los que te invocan', 'fuente de vida y de santidad', 'propiciación por nuestros pecados', 'colmado de oprobios', 'triturado por nuestros pecados', 'hecho obediente hasta la muerte', 'traspasado por una lanza', 'fuente de todo consuelo', 'vida y resurrección nuestra', 'paz y reconciliación nuestra', 'víctima de los pecadores', 'salvación de los que en ti esperan', 'esperanza de los que en ti mueren', 'delicia de todos los santos'],
'fr': ['Fils du Père éternel', 'formé par l’Esprit Saint dans le sein de la Vierge Mère', 'uni substantiellement au Verbe de Dieu', 'd’une majesté infinie', 'temple saint de Dieu', 'tabernacle du Très-Haut', 'maison de Dieu et porte du ciel', 'fournaise ardente de charité', 'sanctuaire de la justice et de l’amour', 'plein de bonté et d’amour', 'abîme de toutes les vertus', 'très digne de toute louange', 'roi et centre de tous les cœurs', 'en qui se trouvent tous les trésors de la sagesse et de la science', 'en qui habite toute la plénitude de la divinité', 'en qui le Père a mis toutes ses complaisances', 'de la plénitude duquel nous avons tous reçu', 'désir des collines éternelles', 'patient et très miséricordieux', 'généreux envers tous ceux qui vous invoquent', 'source de vie et de sainteté', 'propitiation pour nos péchés', 'rassasié d’opprobres', 'broyé à cause de nos crimes', 'obéissant jusqu’à la mort', 'percé par la lance', 'source de toute consolation', 'notre vie et notre résurrection', 'notre paix et notre réconciliation', 'victime des pécheurs', 'salut de ceux qui espèrent en vous', 'espérance de ceux qui meurent en vous', 'délices de tous les saints'],
'pt': ['Filho do Pai eterno', 'formado pelo Espírito Santo no seio da Virgem Mãe', 'unido substancialmente ao Verbo de Deus', 'de majestade infinita', 'templo santo de Deus', 'tabernáculo do Altíssimo', 'casa de Deus e porta do céu', 'fornalha ardente de caridade', 'receptáculo de justiça e de amor', 'cheio de bondade e de amor', 'abismo de todas as virtudes', 'digníssimo de todo o louvor', 'rei e centro de todos os corações', 'no qual estão todos os tesouros da sabedoria e da ciência', 'no qual habita toda a plenitude da divindade', 'no qual o Pai pôs as suas complacências', 'de cuja plenitude todos nós recebemos', 'desejado das colinas eternas', 'paciente e muito misericordioso', 'generoso para com todos os que vos invocam', 'fonte de vida e de santidade', 'propiciação pelos nossos pecados', 'saturado de opróbrios', 'esmagado por causa dos nossos crimes', 'feito obediente até à morte', 'atravessado pela lança', 'fonte de toda a consolação', 'nossa vida e ressurreição', 'nossa paz e reconciliação', 'vítima dos pecadores', 'salvação dos que esperam em vós', 'esperança dos que morrem em vós', 'delícia de todos os santos'],
'it': ['Figlio dell’eterno Padre', 'formato dallo Spirito Santo nel seno della Vergine Madre', 'unito sostanzialmente al Verbo di Dio', 'di maestà infinita', 'tempio santo di Dio', 'tabernacolo dell’Altissimo', 'casa di Dio e porta del cielo', 'fornace ardente di carità', 'santuario della giustizia e dell’amore', 'pieno di bontà e di amore', 'abisso di tutte le virtù', 'degnissimo di ogni lode', 're e centro di tutti i cuori', 'nel quale sono tutti i tesori della sapienza e della scienza', 'nel quale abita tutta la pienezza della divinità', 'nel quale il Padre si è compiaciuto', 'dalla cui pienezza noi tutti abbiamo ricevuto', 'desiderio dei colli eterni', 'paziente e misericordiosissimo', 'generoso verso tutti quelli che ti invocano', 'fonte di vita e di santità', 'propiziazione per i nostri peccati', 'saturato di obbrobri', 'spezzato per i nostri delitti', 'fatto obbediente fino alla morte', 'trafitto dalla lancia', 'fonte di ogni consolazione', 'vita e risurrezione nostra', 'pace e riconciliazione nostra', 'vittima dei peccatori', 'salvezza di chi spera in te', 'speranza di chi muore in te', 'delizia di tutti i santi'],
}
AGNUS = {
'es': ('Cordero de Dios, que quitas el pecado del mundo', ['perdónanos, Señor', 'escúchanos, Señor', 'ten piedad de nosotros']),
'fr': ('Agneau de Dieu, qui effacez les péchés du monde', ['pardonnez-nous, Seigneur', 'exaucez-nous, Seigneur', 'ayez pitié de nous']),
'pt': ('Cordeiro de Deus, que tirais os pecados do mundo', ['perdoai-nos, Senhor', 'ouvi-nos, Senhor', 'tende piedade de nós']),
'it': ('Agnello di Dio, che togli i peccati del mondo', ['perdonaci, o Signore', 'ascoltaci, o Signore', 'abbi pietà di noi']),
}
END = {
'es': ['V. Jesús, manso y humilde de corazón,', 'R. haz mi corazón semejante al tuyo.', 'Oremos.', 'Dios todopoderoso y eterno, mira el Corazón de tu amadísimo Hijo y las alabanzas y satisfacciones que te ofrece en nombre de los pecadores; y, aplacado, concede el perdón a los que imploran tu misericordia, en el nombre del mismo Jesucristo, tu Hijo, que vive y reina contigo en la unidad del Espíritu Santo, Dios, por los siglos de los siglos. Amén.'],
'fr': ['V. Jésus, doux et humble de cœur,', 'R. rendez mon cœur semblable au vôtre.', 'Prions.', 'Dieu tout-puissant et éternel, regardez le Cœur de votre Fils bien-aimé, et les louanges et satisfactions qu’il vous offre au nom des pécheurs ; et, apaisé, accordez le pardon à ceux qui implorent votre miséricorde, au nom de ce même Jésus-Christ, votre Fils, qui vit et règne avec vous dans l’unité du Saint-Esprit, Dieu, pour les siècles des siècles. Amen.'],
'pt': ['V. Jesus, manso e humilde de coração,', 'R. fazei o meu coração semelhante ao vosso.', 'Oremos.', 'Deus omnipotente e eterno, olhai para o Coração do vosso Filho muito amado e para os louvores e satisfações que ele vos oferece em nome dos pecadores; e, aplacado, concedei o perdão aos que imploram a vossa misericórdia, em nome do mesmo Jesus Cristo, vosso Filho, que convosco vive e reina na unidade do Espírito Santo, Deus, por todos os séculos dos séculos. Ámen.'],
'it': ['V. Gesù, mite e umile di cuore,', 'R. rendi il mio cuore simile al tuo.', 'Preghiamo.', 'O Dio onnipotente ed eterno, guarda il Cuore del tuo dilettissimo Figlio e le lodi e le soddisfazioni che egli ti offre a nome dei peccatori; e, placato, concedi il perdono a quanti implorano la tua misericordia, nel nome del medesimo Gesù Cristo tuo Figlio, che vive e regna con te nell’unità dello Spirito Santo, Dio, per tutti i secoli dei secoli. Amen.'],
}
TITLE = {'es': 'Letanías del Sagrado Corazón de Jesús', 'fr': 'Litanies du Sacré-Cœur de Jésus', 'pt': 'Ladainha do Sagrado Coração de Jesus', 'it': 'Litanie del Sacro Cuore di Gesù'}
NOTE = {
'es': 'Aprobadas para toda la Iglesia en 1899. Donde una línea no tiene respuesta, se responde «ten piedad de nosotros».',
'fr': 'Approuvées pour toute l’Église en 1899. Quand une ligne n’a pas de réponse, on répond « ayez pitié de nous ».',
'pt': 'Aprovada para toda a Igreja em 1899. Onde uma linha não tem resposta, responde-se «tende piedade de nós».',
'it': 'Approvate per tutta la Chiesa nel 1899. Dove una riga non ha risposta, si risponde «abbi pietà di noi».',
}
STANDALONE = {11, 18, 31}
T = {}
for l in LANGS:
    inv = INV[l]; assert len(inv) == 33, (l, len(inv))
    h, m = HEART[l], MERCY[l]
    p = KYRIE[l] + HEAR[l] + [f'{t}, {m}.' for t in TRINITY[l]]
    p.append(f'{h}, {inv[0]}, {m}.')
    k = 1
    for i in range(10, 44):
        if i in STANDALONE: p.append(m[0].upper() + m[1:] + '.')
        else: p.append(f'{h}, {inv[k]},'); k += 1
    p.append(f'{h}, {inv[k]}, {m}.'); assert k == 32
    a, rs = AGNUS[l]
    p += [f'{a}, {r}.' for r in rs] + END[l]
    assert len(p) == 52, len(p)
    T[l] = {'title': TITLE[l], 'note': NOTE[l], 'sections': [('', p)]}
