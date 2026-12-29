// Généré automatiquement depuis assets/chapters/31.invocations.html.
// ATTENTION : contenu religieux extrait automatiquement par découpage
// heuristique (motifs "Celui qui", "La lecture", "-«...", etc.), texte
// nettement moins régulier que celui des nafilas de Ramadan — RELECTURE
// COMPLÈTE REQUISE avant mise en prod. En particulier :
// - Les titres courts sont dérivés de la première formule citée ou, à
//   défaut, des premiers caractères du texte : à vérifier/raccourcir.
// - Certaines entrées peuvent être mal découpées (fragment coupé au milieu
//   d'une idée) : comparer avec le texte original du chapitre si un doute.

/// Une invocation ou un groupe thématique (ex. "Lecture du Coran") pouvant
/// contenir des sous-invocations (ex. les du'as de prosternation par sourate).
class InvocationEntry {
  final String title;
  final String text;
  final List<InvocationEntry> children;
  /// Catégorie optionnelle pour un marquage visuel discret (ex. 'salawat'
  /// pour les invocations sur le Prophète, en fin de chapitre).
  final String? category;

  const InvocationEntry({
    required this.title,
    required this.text,
    this.children = const [],
    this.category,
  });
}

final List<InvocationEntry> invocationList = [
  InvocationEntry(
    title: 'Bismilahi Rahmani Rahimi',
    text: '«Bismilahi Rahmani Rahimi » est notre rempart contre les djinns.',
  ),
  InvocationEntry(
    title: 'Basmala',
    text: 'Celui qui le dit avec tout le sérieux et la correction requise se verra absous de 4 000 péchés pour chacune des lettres composant cette «Basmala». De même pour chaque lettre, on comptabilisera en son nom (4 000) bénédictions, en outre, il bénéficiera de 4 000 grades.',
  ),
  InvocationEntry(
    title: 'Bismilahi Rahmani Rahimi',
    text: 'Celui qui le récite avec tout le sérieux et la correction requise sera préservé des anges qui gardent l’enfer. Donc celui qui en montant sur une monture ou un véhicule (dâbah) dit «Bismilahi Rahmani Rahimi» et y ajoute «Alhamdou Lilahi leuzi akhardana wama kouna lahô moukhi rinina wa inna ila rabina lamoune khalibouna», bénéficiera de bénédictions aussi importantes en quantités que le nombre de pas effectués jusqu’à ce qu’il descende.',
  ),
  InvocationEntry(
    title: 'Fatiha',
    text: 'Celui qui chaque fois avant de s’endormir récite la «Fatiha» 4 fois, «Koul houwa allahou» (3 fois) dit «Soubhana lâh i wal Hamdoulilahi wa Lâhilahoula lahou wal Lahou Akbarou wala hawla wala khouwata ila Bilahil Haleyyil Azimi» (4 fois), puis «Astafourlahil hazimal leuzi la ilaha ila houwa hayal khayôma» (10 fois) puis enfin «Alamouma salli ala badrit tamame Alahouma salli halla Nouri zalame allahouma salli alâ miftâhi dari Salam. Allahouma salli alâh chafihi djamih laname» (10 fois) sera considéré comme quelqu’un qui a offert en aumône à un «Miskin» musulman démuni 4 000 dinars en or, il sera considéré comme quelqu’un qui a lu le Coran en entier ; il sera également considéré comme quelqu’un à qui ses pairs ont pardonné toutes ses fautes. En outre, il mérite sa place au Paradis.',
  ),
  InvocationEntry(
    title: 'La ilaha ila lahou Mouhamadou Rassoulou Lahi salla lahou…',
    text: 'Invoquer le nom de Dieu est plus méritoire que tout le reste. Parmi les multiples façons d’invoquer les noms de Dieu «La ilaha ila lahou Mouhamadou Rassoulou Lahi salla lahou Tahala haleyi wa salama » en est la plus méritoire ; Dieu seul sait l’importance des bénédictions qu’on peut en tirer si on le dit tout le temps. Donner de l’aumône, aider un musulman dans le besoin, entretenir les liens de parenté font partie des actes les plus méritoires. Le jour du jugement dernier lorsque Dieu posera le remuant « Sirate » comme un pont sur le gouffre de l’enfer, lorsque l’angoisse aura gagné tout le monde, alors Dieu ordonnera à un ange d’appeler à haute voix ceux qui oeuvraient pour les musulmans, ceux qui les assistaient dans leurs besoins, ceux qui prélevaient l’aumône et ceux là de répondre « Nous voici ». Il leur dira d’aller directement au Paradis sans jugement. Une seule aumône peut valoir le Paradis au père de famille, à sa femme chargée de préparer ce repas et au boy chargé de l’apporter au mendiant. L’aumône préserve contre les calamités, contre une mort subite et brutale, elle calme la colère divine, annule les péchés, guérit un malade, sert d’abri à son auteur le jour du jugement dernier, elle multiplie les chances d’acquisition de biens et préserve ces derniers, elle adoucit les épreuves du jugement, elle pèse lourd sur le plateau des bienfaits (le jour du jugement dernier), elle facilite la traversée de « Siraat », elle élève en grades (daradia) au paradis, elle rejouit le Tout Puissant et irrite satan. Si l’on pouvait donner en aumône quelque chose si petit soit-il, ne serait ce qu’un biscuit, ce serait une excellente chose. Cependant il n’est pas recommandé de l’offrir à une personne de mauvaise moeurs, il n’est pas non plus recommandé d’aller l’offrir ailleurs alors que dans son propre entourage résident des nécessiteux.',
  ),
  InvocationEntry(
    title: 'L’aumône',
    text: 'Celui qui n’aa rien à offrir en aumône peut se contenter de :\n- effectuer 2 rakas au milieu de la matinée\n- dire « Soubhana lahi » chaque pas qui mène à la Mosquée\n- balayer la mosquée, l’éckairer\n- recommander le bien, interdire le mal\n- et tout ce que l’on donne à ceux qui vous frappent ou disent du mal de vous et ce pour éviter de faire salir la peau\n- enlever de la route tout ce qui est de nature à faire du mal ou à salir\n- guider un aveugle en lui prenant sa canne\n- saluer un musulman tout en lui manifestant sa bonne humeur, l’aider en cas de besoin, prier pour lui, lui prêter ce dont il an besoin, lui rendre visite lorsqu’il tombe malade, porter un mort sur sa tête, accompagner un mort jusqu’à sa dernière demeure, présenter ses condoléances à la famille d’un mort.\n\nTous ces actes ont la même valeur que l’aumône.',
  ),
  InvocationEntry(
    title: 'Lecture du Coran',
    text: 'Lire le Coran est une manière d’invoquer le nom d’Allah. Il faut s’efforcer d’en lire quelque sourates par jour ne serait ceque 3 « Izib » et ce sans interruption. Il est recommandé à celui qui lit le Coran d’être en état de pûreté totale en ce qui concerne son corps, les habits qu’on porte et l’endroit où on le lit. Il est tout aussi recommandé en le faisant de se tourner vers la Kaaba, d’y mettre du sérieux et de la rigueur, toute la foi et l’humilité requises, il faut également réfléchir sur le sens des mots si l’on en est capable. On doit avoir dans l’esprit qu’on est devant Dieu, qu’on s’adresse à Lui et qu’il nous voit. Il est recommandé pour ce faire d’en répartir la lecture dans la semaine, la réparition peut se faire de la mnière suivante : Cette façon de lire le Coran se nomme « Soubouhou », qui commence\n- le dimanche : de la sourate « Bakhara » jusqu’à la sourate « Nissah-i »\n- le lundi : de la sourate « Maa idati » jusqu’à la sourate « Tawbati »\n- le mardi : de la sourate « Younoussa » jusqu’à la sourate « Nahli »\n- le mercredi : de la sourate « Israa i » jusqu’à la sourate « Fourkhane »\n- le jeudi : de la sourate « Chouharâ-i » jusqu’à la sourate « Yassi »\n- le vendredi : de la sourate « Sâfati » jusqu’à la sourate « Houdiourâte »\n- le samedi : de la sourate « Madjiidi » jusqu’à la sourate « Nassi »\n\nPendant la lecture du Coran, la tradition veut que l’on se prosterne chaque fois que de besoin de même que ceux qui écoutent, si ces derniers sont en état de pureté. Pour cette prosternation on dit « Allahou Akbar » en se baissant, et en se relevant mais on ne récite pas le « Tachawoud » ni ne lève les bras. La prosternation n’est pas recommandé dans le moment qui précède immédiatement le lever du soleil ; elle est formellement interdite lorsque le soleil commence à se lever, à se coucher ainsi que pendant le sermon de l’Iman le vendredi. Au moment de prosternation, il est recommandé de formuler des prières en rapport avec ce à quoi le verset fait allusion.',
    children: [
      InvocationEntry(
        title: 'asdioudôna',
        text: 'Si la prosternation se situe au niveau du mot « Asdioudôna » de la sourate « Lakh rafe », on dit ceci « Sadiatou biwadji hinne zalîne li rabine dialîline sadiad toubi wadjihi yal fânî lirabiyal bâkhî sadiatou lilâhil leuzi khalakhani wasawrani wa chakha samhî wa bassari ».',
      ),
      InvocationEntry(
        title: 'walâ sâlli',
        text: 'Si la prosternation se situe au niveau du mot « Walâ sâlli» de la sourate « Rahdi » on dira « La ilaha ila anta soubhanaka wa bihamdika rabi hamiltou sô ane wa zalamtou nafsi fatoub halaya inaka anta tawâbou rahîmou la ilaha ila anta soubhanaka wa bihamdika rabi hamiltou sô ane wa zalamtou nafsi fakh firlî inaka antal khafôrouz rahimoune lâ ilaha ila anta soubhanaka wa bihamdika rabî hamiltou sô ane wa zalamtou nafsi far hamni inaka anta arhamour râhimina ».',
      ),
      InvocationEntry(
        title: 'mayoumarouna',
        text: 'Si la prosternation se situe au niveau du mot « Mayoumarouna » de la sourate « Nahli » on dira « Allahouma inaka tahlamou sirî hala niyatî fakh bal mahzirati wa tahlamou hâ diati fa ahtini souwli wa tahlamou mâ fî nafsi fakh firli zounôbi ».',
      ),
      InvocationEntry(
        title: 'khouchou hanne',
        text: 'Si la prosternation se situe au niveau du mot « Khouchou hanne » de la sourate « Lissâi » on dira ceci « Allahouma idjhalnî minal bâkînal khachi hîna laka ».',
      ),
      InvocationEntry(
        title: 'wa boukiyane',
        text: 'Si la prosternation se situe au niveau du mot « Wa boukiyane » de a sourate « Mariamou » on dira ceci « Allahouma adj halni mine hibâdikal mounhami haley himous sâdjidîna lakal bâkina hinda tilawati ayâtika ».',
      ),
      InvocationEntry(
        title: 'mâ yacha',
        text: 'Si la prosternation se situe au niveau du mot « Mâ yacha » ou de la sourate « Al Hadji » on dira ceci « Rabana zalamna ane foussanâ wa ine lametakhfirlanâ wa tarkhamna lanakô nane nâ minal khassirîna soubhanakal lâhouma wa bihamdika tabaraka ismouka wa tahala diadouka la ilaha ila anta zalamtou nafsi fakh firlî zounôbî fa inahô la yakh firou zounôba ila anta ».',
      ),
      InvocationEntry(
        title: 'noufourane',
        text: 'Si la prosternation se situe au niveau du mot « Noufourane » de la sourate « Al fourkhane » on dira ceci « Allahouma laka sadiadia sawâtdi wa khayâli wa bika âmana fou wâdi abô ou laka bî nihami wa akhtarifou laka bi zani halaya zalamtou nafsi fakh firli inaho lâ yakhfirou zounôba ila anta à honzou bihaf wika mine houkhô batika wa a honzou bi rahmatika mine mikhmatika wa a honzou biri dâka mine soukhtika wa a honzou bika minka la ouhsi sana ane haleyka, antakama asnaïta hala nafsika allahouma ourzoukhni hilmane yanfahouni wa hamalane yarfahouni ».',
      ),
      InvocationEntry(
        title: 'azîmi',
        text: 'Si la prosternation se situe au niveau du mot « Azîmi » de la sourate « Namli » on dira ceci : « Sadiada wadjhî leuzi khalakha hô wa sawara hô wa sakhala samhahô wa bassarahô bi lawli hi wa khouwatihi fatabaraka lahou ahzânou khâlikhîna ».',
      ),
      InvocationEntry(
        title: 'la yastakbirouna',
        text: 'Si la prosternation se situe au niveau du mot « La yastakbirouna », de la sourate « Sadjdati » on dira ceci « Allahouma idjal halnî mina sâdjidina liwadj hikal mousabihîna bi hamdika wa a houzou bika ane akôna minal moustakbirina ane amrika ».',
      ),
      InvocationEntry(
        title: 'wa anaba',
        text: 'Si la prosternation se situe au niveau du mot « Wa anaba » de la sourate « Dawouda » on dira ceci « Allahouma adjihal lî hâzi hîs sadjadata hindaka zouhrane wa ahzime lî bihâ adjirane wa dah hanî biha wizrane wa takhbalhâ mini kamâ takha baltahâ mine habdi ka dawouda haleyhi wa hala diamihil an biyaki wal moursalina assalatouwa sallame ».',
      ),
      InvocationEntry(
        title: 'tahboudôna',
        text: 'Si la prosternation se situe au niveau du mot « Tahboudôna » de la sourate « Fousilate », on dira ceci « Sadiadtou lilahi wahdahô la likhaïrihi allahouma ikhfirli bihâ koulla sanlin wa houta hanî bihâ koulla wisri wa yassirlî bihâ koulla matlabin war fahli biha koulla zikrine wa daradjatine fi khouyouri daraïni âmine ».',
      ),
      InvocationEntry(
        title: 'azimi',
        text: 'Si la prosternation se situe au niveau du mot « Azimi » de la sourate « Mamli » on dira ceci : « Sadiada wadjhî leuzi khalakha hô wa sawara hô wa sakhaha samhahô wa bassarahô bilawli hiwa khouwatihi fatabaraka lahou ahzânou khâlikhîna ». Lorsqu’onaura terminé la lecture du Coran, on pourra solliciter au nom de Dieu tout ce que l’on désire. Si la lecture du Coran est destinée à un mort, il faudra auparavant en formuler l’intention et prier pour qu’il lui fasse bénéficier des bienfaits liés à l’acte. Les sourates « Bakhara » et « Imrane » intercèderont auprès de Dieu le jour du jugement en faveur de celui qui les lit régulièrement ici bas.',
      ),
    ],
  ),
  InvocationEntry(
    title: 'Bakhara',
    text: 'La lecture de la sourate « Bakhara » dans une chambre constitue un rempart contre satan et les djinns pendant une durée de 3 jours.',
  ),
  InvocationEntry(
    title: 'Bakhara',
    text: 'La lecture des sourates « Bakhara » et « Imrane » pendant une nuit permettra à son auteur de faire partie des hommes les plus pieux sur terre.',
  ),
  InvocationEntry(
    title: 'Imrane',
    text: 'Si on lit la sourate « Imrane » le vendredi, tous les anges s’emploieront à prier (gnanal) pour nous jusqu’au coucher du soleil.',
  ),
  InvocationEntry(
    title: 'Ayatoul koursiyou',
    text: 'La lecture du verset « Ayatoul koursiyou » (4 fois) équivaut à la lecture du Coran en entier.',
  ),
  InvocationEntry(
    title: 'Imrane',
    text: 'La lecture du dernier verset de la sourat « Imrane » pendant la nuit équivaut à passer la nuit à prier. Les six versets suivants ont la même importance que 1 000 autres versets, il s’agit le : 1... Bismilahi rahmani rahimi sabbaha lilahi mafi samawati walardi wa houwa azizoul akimou 2... Leuhô moulkou samawati walardi youh yî wa youmîtou wa houwa hala koulli chaîne khadiroune 3... Houwalawalou walakhirou wazâhirou wa bâtinou wa houwa bi koulli chayine halimoune 4... Houwa leuzi khalakhas samawati walardi fi sitati ayâmine soumas tawa halal harchi yahlamou mâ yaloudiou filardi wama yah ridiou mine hâ wama yannzilou mina samâ-i wamâ yahroudiou fîhâ wa houwa maahakoumo aïna mâ koutoume wa lahou bimâ tahmalôna bassîroune 5... Leuho moulkous samawati wa lard iwa ila lahi tourdiahoul oumôrou 6... yôtidioul laïla fi nahâri wa yôlidioun nahara fi laïli wa houwa halimou bizati soudouri',
  ),
  InvocationEntry(
    title: 'Al kafirouna',
    text: 'La récitation de la sourate « Al kafirouna » (4 fois) ainsi que celle de la « Iza Dia-a » (4 fois) équivaut à la lecture entière du Coran.',
  ),
  InvocationEntry(
    title: 'Hâdiyâti',
    text: 'La récitation de la sourate « Hâdiyâti » ainsi que celle de « Izazoulzilati » équivaut à la lecture de la moitié du Coran.',
  ),
  InvocationEntry(
    title: 'likhlass',
    text: 'La récitation de « Likhlass » (3 fois) équivaut à la lecture du Coran en entier.',
  ),
  InvocationEntry(
    title: 'falahi',
    text: 'La récitation dessourates « Falahi » et « Nassi » constitue le meilleur moyen de se protéger contre les maux.',
  ),
  InvocationEntry(
    title: 'koursiyou',
    text: 'Celui qui prend l’habitude de faire le verset « Koursiyou », la sourate « Akhân » ainsi que les 3 versets suivants matin et soir sera préservé contre les dangers. Les 3 versets sont les suivants :\n- « Bismilahi rahmani rahimi »\n- « Himine tanziloul kitâbi mina lahi hazizil hikhâbi »\n- « Khafiri zeunn-bi wa khabili tawbi chadidil hikhâbi »\n- « Ztawli la ilaha ila houwa ileyhil massirou »\n\nAu lieu de perdre son temps à dire des grossièretés ou à parler de tout et de rien, il est préférable de dire :\n- soubhan lahi wabi hamdihi soubhana lahil hazimi\n- ou encore\n- soubhana lahi wal hamdou lilahi wa la ilaha ila lahou wal lâhou akbar wala hawla wala kouwata ila bilâhi aliyil azimi\n\nLa répétition de ces versets est plus importante que tout ce qu’il y a dans ce bas monde à plus forte raison que de dire des grossièretés.',
  ),
  InvocationEntry(
    title: 'Assalâmou aleyka ayouha nabiyou warahmatou lahi tahala wa…',
    text: 'Toute personne qui veut être préservée contre la perte de la foi contre les épreuves de la tombe doit éviter ce qui suit :\n- regarder une femme tierce\n- mentir\n- calomnier\n- mettre en mal des personnes, les unes contre les autres\n- trahir quelqu’un\n- ne pas attendre l’écoulement complet de l’urine après la miction\n- on doit également s’acquitter régulièrement des cinq prières, invoquer souvent le nom d’Allah, invoquer le nom du Prophète, lire le Coran, donner l’aumône et dire chaque jour : « Assalâmou aleyka ayouha nabiyou warahmatou lahi tahala wa barakatouhô » (100 fois)',
  ),
  InvocationEntry(
    title: 'doukhâni',
    text: 'Celui qui lit ou (écrire) la sourate « Doukhâni » la nuit sera basous.',
  ),
  InvocationEntry(
    title: 'khoul houwa allahou',
    text: 'Celui qui lit ou récite « Khoul houwa allahou » (100 fois) en un jour sera absous de (50 ans) de péchés.',
  ),
  InvocationEntry(
    title: 'yassine',
    text: 'Celui qui lit la sourate « Yassine » se verra pardonner tout ce qu’il a fait depuis son existence.',
  ),
  InvocationEntry(
    title: 'Soubhânazil moulki wal malakout soubhanazil wal diabarout…',
    text: 'Celui qui dit une seule fois le verset sera absous, il s’agit de : « Soubhânazil moulki wal malakout soubhanazil wal diabarout soubhanal hayi leuzi lâyamôtou soubôhoune khoudossoune raboul mala-ikati warôhi ».',
  ),
  InvocationEntry(
    title: 'Allahouma anta rabi.. Jusqu’à illa anta',
    text: 'Celui qui prend l’habitude de dire « Allahouma anta rabi.. Jusqu’à illa anta » (1 fois) matin et soir) sera absous.',
  ),
  InvocationEntry(
    title: 'lawa ansalnâ',
    text: 'Celui qui lit ou (récite) « Lawa ansalnâ » jusqu ‘à « Bakîmou » sera basous.',
  ),
  InvocationEntry(
    title: 'soubhana lahi wal hamdoulilahi wala ilaha ila lahouwa ala…',
    text: 'Celui qui dit « Soubhana lahi wal hamdoulilahi wala ilaha ila lahouwa alahou akbar wala hawla wala khouwata ila hil aliyil hâzimi hadada mâ halima wa mi hall mâ alline wazinata mâ halima » sera absous.',
  ),
  InvocationEntry(
    title: 'Mouchabahatou acharatou',
    text: 'On n’enregistrera jamais de péchés à celui qui prend l’habitude de dire le wird « Mouchabahatou acharatou » matin et soir (wird).',
  ),
  InvocationEntry(
    title: 'Takbir',
    text: 'Celui qui debout au bord de la mer, se met à en compter les vagues jusqu’au nombre de 40 et qui pour chaque vague fait le « Takbir » (Allahou Akbar) sera absous. Celui qui guide un aveugle en lui tenant la canne sur quarante pas sera absous et rien ne l’empêchera d’aller au Paradis. Celui qui se donne la peine d’aider un musulman dans le besoin sera absous (de tous ses péchés) et sera préservé contre l’hypocrisie et contre l’enfer.',
  ),
  InvocationEntry(
    title: 'Allahou Akbar',
    text: 'Celui qui dit 100 fois « Allahou Akbar » sera absous.',
  ),
  InvocationEntry(
    title: 'Soubhana lahi',
    text: 'Celui qui dit 100 fois « Soubhana lahi » sera considéré comme quelqu’un qui a rendu la liberté à (100) esclaves.',
  ),
  InvocationEntry(
    title: 'Al hamdou lilahi',
    text: 'Celui qui dit (100 fois) « Al hamdou lilahi » sera considéré comme quelqu’un qui a donné en aumône 100 chameaux.',
  ),
  InvocationEntry(
    title: 'Alhamdou lilahi leuzi att hamini hazat tahâma waraza khan…',
    text: 'Celui qui, après avoir pris son repas dit « Alhamdou lilahi leuzi att hamini hazat tahâma waraza khanihi mine khaï minî wala khouwatine » sera absous (de tous ses péchés).',
  ),
  InvocationEntry(
    title: 'Invoquer le nom du Prophète',
    text: 'Il faut cependant noter qu’invoquer le nom du Prophète « Sala lahou tahala aleyhi wa salame » a beaucoup plus d’intérêt que toutes ces prières. Invoquer le nom du prophète ne serait-ce qu’une fois sa vie est une obligation divine. C’est pourquoi il est fortement recommandé de le faire. Dieu seul sait le bénéfice qu’on peut en tirer en l’invoquant une infinité de fois. Plus on invoque son nom plus on aura d’épouses au Paradis et plus on s’éloignera de l’enfer. Cela nous procure d’autres choses qu’il n’est pas possible d’évoquer (par écrit), mais tout ce qui préserve contre les feux de l’enfer et nous permet par la même occasion d’aller au Paradis constitue pleinement un motif de satisfaction.',
    category: 'salawat',
  ),
  InvocationEntry(
    title: 'Allahouma Sali alâ seydina mouhamadine wa alâ ali saydina…',
    text: 'Les litanies sont si nombreuses qu’il est impossible de les énumérer. Cependant nous allons en citer quelques unes qui permettent à ceux que cela intéresse d’en choisir celles qui leur conviennent Les voici : « Allahouma Sali alâ seydina mouhamadine wa alâ ali saydina mouhamadine kama sallayta ala ibrahima wa alâ ali ibrahima wa barik alâ saydina Mouhamadine wa ala seydina mouhamadine kana barakta ala ibrahima wa ala ali ibrahima fil âlamina inaka hamidoune madjidoune ». Cette litanie est la plus complète de toutes les autres. C’est pour cela qu’on l’ajoute au dernier Tachaoude précédent le salut final.',
    category: 'salawat',
  ),
  InvocationEntry(
    title: 'Allahou salli ala sayidina Mouhamadine wa anezilhou alman…',
    text: '« Allahou salli ala sayidina Mouhamadine wa anezilhou almane zilal moukharaba mineka yawmal khiyamati ». Celui qui dit cette prière bénéficiera de l’intercession du Prophète (PSL).',
    category: 'salawat',
  ),
  InvocationEntry(
    title: 'Allahouma salli alâ rôhi sayidina Mouhamadine filarwâhi w…',
    text: '« Allahouma salli alâ rôhi sayidina Mouhamadine filarwâhi wa alâ djazadihi fil adjsâdi wa alâ khabrihi fil khoubôri ». Celui qui dit cette prière n’ira pas en enfer.',
    category: 'salawat',
  ),
  InvocationEntry(
    title: 'Allahouma salli alâ sayidina Mouhamadine wa ala ali sayid…',
    text: '« Allahouma salli alâ sayidina Mouhamadine wa ala ali sayidina Mouhamadine fi lawalîna wal akhrina wa fil mala il lahla ila yawmiddini », il n’ y a pas meilleure prière que celle -ci.',
    category: 'salawat',
  ),
  InvocationEntry(
    title: 'Allahouma salli ala sayidina Mouhamadine wa ala ali sayid…',
    text: '« Allahouma salli ala sayidina Mouhamadine wa ala ali sayidina Mouhamadine salatane tahônou laka ridâ ane wali hakh-î-ada ane wa hâtihil wa silata wal malakhamal Mahmouda leuzi wa ad-tahou ». Celui qui dit cette prière bénéficiera de l’intercession du Prophète (PSL).',
    category: 'salawat',
  ),
  InvocationEntry(
    title: 'Allahouma salli alâ sayidina Mouhamadine abdika wa rassou…',
    text: '« Allahouma salli alâ sayidina Mouhamadine abdika wa rassoulika wa salihalal mouminina wa mouminati wal mouslimina wal mouslimati ». Celui qui dit cette prière sera considéré comme celui qui a donné à manger à sa faim à son prochain.',
    category: 'salawat',
  ),
  InvocationEntry(
    title: 'Allahouma alâ Mouhamadine',
    text: '« Allahouma alâ Mouhamadine ». Celui qui dit cette litanie se verra ouvrir 70 portes dispensatrices de la miséricorde divine, il sera aimé de Dieu et des Musulmans, seuls les hypocrites le haïront.',
    category: 'salawat',
  ),
  InvocationEntry(
    title: 'Allahouma salli ala sayidina Mouhamadine wa ala alihi wa…',
    text: '« Allahouma salli ala sayidina Mouhamadine wa ala alihi wa salime ». Celui qui dit cette prière sera immédiatement absous.',
    category: 'salawat',
  ),
  InvocationEntry(
    title: 'Allahouma yâraba saydina Mouhamadine wa ali saydina Mouha…',
    text: '« Allahouma yâraba saydina Mouhamadine wa ali saydina Mouhamadine salli ala sayidina Mouhamadine wa ala ali sayidina Mouhamadine wa ahti sayidina Mouhamadane sallalahou tahala aleyhi wa salama adaradjatar rafiata wal wazilata fil djanata. Allahouma yâraba sayidina Mouhamadine wa ali sayidinaMouhamadine idedjizi sayidina Mouhamadane sallalahou tahala aleyi wa salama annâmâhouwa ahlouhou ». Celui qui dit cette prière se verra affecté 70 anges qui s’emploieront à enregistrer des bienfaits en sa faveur pendant 1000 jours.',
    category: 'salawat',
  ),
  InvocationEntry(
    title: 'Allahouma salli alâ sayidina Mouhamadine wa ala ali sayid…',
    text: '« Allahouma salli alâ sayidina Mouhamadine wa ala ali sayidina Mouhamadine wa ala ali baïti hî » ; si on dit cette prière régulièrement 100 fois par jour, Dieu satisfera tous nos besoins ici bas et dans l’au-delà.',
    category: 'salawat',
  ),
  InvocationEntry(
    title: 'Allahouma salli hala saydina mouhamadine fil lawalina wa…',
    text: '« Allahouma salli hala saydina mouhamadine fil lawalina wa salli hala saydina mouhamadine fil lakhirina wa salli hala saydina mouhamadine fin nabi yîna wa salli hala saydina mouhamadine fil moursaline. wa salli hala sayidina mouhamadine fil malâ il ahla ila yawmid dîni ». Celui qui dit régulièrement cette prière matin et soir (3 fois) bénéficiera de la remise de ses péchés et tous ses besoins seront satisfaits ici bas et dans l’au-delà.',
    category: 'salawat',
  ),
  InvocationEntry(
    title: 'Allahouma salli hala sayidina mouhamadine hadadamâ fi hil…',
    text: '« Allahouma salli hala sayidina mouhamadine hadadamâ fi hilmi lahi sallatane dâ-i matane bi dawâmi moulki lâhi ». Celui qui dit cette prière (1000 fois) tous les vendredi sera heureux dans ce monde et dans l’autre.',
    category: 'salawat',
  ),
  InvocationEntry(
    title: 'Allahouma salli hala sayidina mouhamadine wa hala alihi w…',
    text: '« Allahouma salli hala sayidina mouhamadine wa hala alihi wa sahbihi wa salama bi hadadi koulli harfine diarâ bihil khalamou ». Celui qui dit cette prière (10 fois) tous les jours après la prière du Maghreb (timis) avant de parler à uqui que ce soit, conservera sa foi jusqu’à sa mort.',
    category: 'salawat',
  ),
  InvocationEntry(
    title: 'Allahouma Sali hala saydina mouhamadine wa hala alihi wa…',
    text: '« Allahouma Sali hala saydina mouhamadine wa hala alihi wa sahbihi salata ahly samawâti wal ardi haleyhi wa adjiri yâ mawlâna loutfakal khafiya fî amri wa arni sira djamili sounhika fîmâ a moulouhô minka ya rabal hâlamina ». Celui qui dit (1000 fois) cette prière pour n’importe quel besoin, Dieu le satisfera.',
    category: 'salawat',
  ),
  InvocationEntry(
    title: 'Allahouma salli hala sayidina mouhamadine habdika wa nabi…',
    text: '« Allahouma salli hala sayidina mouhamadine habdika wa nabiyika wa rassoulika nabiyi loumiyi wa hala halihi wa sahbihi wa salime », cette prière dite (100 fois) par jour, permet de voir le Prophète en état de veille.',
    category: 'salawat',
  ),
  InvocationEntry(
    title: 'Allahouma salli hala sayidina wa mawlana mouhamadine nabî…',
    text: '« Allahouma salli hala sayidina wa mawlana mouhamadine nabîyi wa hala alihi wa sahbihi wa salame taslimane ». Celui qui dit ctte prière (80 fois) tous les vendredi sera basous de péchés comme pendant (80 ans) avant qu’il ne quitte le lieu où il a effectué la prière du takoussane (asr) en outre il bénéiciera de (80 ans) de dévotion à Dieu.',
    category: 'salawat',
  ),
  InvocationEntry(
    title: 'Allahouma salli hala nouril anewâr wa sîril asrar wa tiry…',
    text: '« Allahouma salli hala nouril anewâr wa sîril asrar wa tiryâkhil akh-yare wa miftahi bâbil yassari saydina mouhamadine al moukhtar wa alihil athar wa ash-â bihil akhyar hadada nihami lâhi waifdâlihi ». Celui qui dit (100 fois) cette prière verra tous ses besoins satisfaits, il guérira de toutes ses angoisses, il trouvera des solutions à tous ses maux, il aura l’intelligence du cœur (leeral xol) et tant d’autres faveurs.',
    category: 'salawat',
  ),
  InvocationEntry(
    title: 'Allahouma salli hala saydina mouhamadine sallâtane tounad…',
    text: '« Allahouma salli hala saydina mouhamadine sallâtane tounad djîna biha mine diamihil ah wâli wal âfâti wa takhdilana biha diamihal hâdjâti watouta hirouna biha mine diamihissayi âti wa tarfahouna biha hindaka ahladdaradiati wa toubalikhouna biha akhsal khâyâti mine diamihil khaïrâti fil hayati wa bahdal mamai ». Celui qui dit (1000 fois) cette prière pourun besoin donné le verra satisfait.',
    category: 'salawat',
  ),
  InvocationEntry(
    title: 'Salla lahou hala nabiyina mouhamadine koula mâzakarahous…',
    text: '« Salla lahou hala nabiyina mouhamadine koula mâzakarahous zâkirôna wa khafala hane zikrihil khâfillôma ». Celui qui dit cette prière ne connaîtra pas d’épreuves (au jugement dernier).',
    category: 'salawat',
  ),
  InvocationEntry(
    title: 'Allahouma salli hala sayidina mouhamadine nabiyil loumiyi…',
    text: '« Allahouma salli hala sayidina mouhamadine nabiyil loumiyi wa hala alihi wa sahbihi wa sallama hadada mâ halimta wa zinata mâ halimta wa mil amâ halimta ». Celui quidit cette prière sera absous.',
    category: 'salawat',
  ),
  InvocationEntry(
    title: 'Allahouma iniya ashalouka bika antousaliya wa toussalima…',
    text: '« Allahouma iniya ashalouka bika antousaliya wa toussalima wa toubârika hala sayidina mouhamadine wa hala sâ iril ane biyâ i wal moursalina wa hala alihime wa ashâbihime adimahîna wa ane takh firalî mâ adâ wa tahfazani fimâ bakhiya ». A cette preière sont liés beaucoup de bienfaits.',
    category: 'salawat',
  ),
  InvocationEntry(
    title: 'Allahouma salli wa salime wa barik hala saydina mouhamadi…',
    text: '« Allahouma salli wa salime wa barik hala saydina mouhamadine an noris zâtiyi wa sirris sari fi sâ-iril asmâ-i was sifâti ». Celui qui dit (500 fois) cette prière sera guéri de toutes ses angoisses.',
    category: 'salawat',
  ),
  InvocationEntry(
    title: 'Allahouma salli wassalim wa bârrick hala sayidina wa mawl…',
    text: '« Allahouma salli wassalim wa bârrick hala sayidina wa mawlâna mouhamadine al fâtihi lima ouch likha wal khâtimi limâ sabakha wa nassiril hakha bil hakhi wal hâdi ila sirratikal moustakhim salla lahou tahala alayhi wa alaa âlihi wa asshabihi hakha khadrihi wa mikh dâri hil hazimi ». Celui qui dit cette prière une seule fois dans sa vie ne sera pas jeté dans les feux de l’enfer, celui qui la dit (100 fois) tous les jours bénéficiera de la remise de ses péchés en outre, tous ses besoins seront satisfaits.',
    category: 'salawat',
  ),
  InvocationEntry(
    title: 'Allahouma salli wa salliml wa bârik hala sayidina mouhama…',
    text: '« Allahouma salli wa salliml wa bârik hala sayidina mouhamadine wa alla ali sayidina mouhamadine fi koulli lame hatine wa nafassi sin bi hadadi kouli mahlômine laka », Le Prophète (PSL) intercédera en faveur de celui qui dit cette prière (100 fois) ainsi qu’en faveur de ses parents.',
    category: 'salawat',
  ),
  InvocationEntry(
    title: 'Allahouma salli hala sayidina mouhamadine wa hala alihi s…',
    text: '« Allahouma salli hala sayidina mouhamadine wa hala alihi sallatane lâni hayâtalahâ kamâ lânihayata li kamâ lika wa adi kamalihi ». Celui qui dit (7 fois) cette prière ne sera pas précipité dans les feux de l’enfer. Celui qui la dit toujours après la prière du Maghreb (timis) aura une bonne mémoire.',
    category: 'salawat',
  ),
  InvocationEntry(
    title: 'Allahouma salli hala sayidina mouhamadine wa hala alihi w…',
    text: '« Allahouma salli hala sayidina mouhamadine wa hala alihi wa sahbihi wa sallim taslimane bîkhadri azamati zâtika fi koully wakhtinewa hiinine », cette prière est dispensatrice de beaucoup de bienfaits.',
    category: 'salawat',
  ),
  InvocationEntry(
    title: 'Soubhana lahi wal hamdoulilahi wa la ilaha ila lahou akba…',
    text: '« Soubhana lahi wal hamdoulilahi wa la ilaha ila lahou akbar wa lâ hawla wala khouwata ila bilahil haliyil hazîmi adada makhalakha lahou wa hadada mâ houwa khâlikhoune wa zinata makhalakha wa zinata mâ houwa khâlikhoune wa mil amâkha-lakha wa mil amâ houwa khâlikhoune wa mil assamawâtihi wa mil ha ardii wa misla zâlika wa adhafa zâlika wa milama châ amine bahda wa hadada khalkhihi wa zinata archihi wa rida nafsihi wa mountaha rahmatihi wa midada alimâtihi wa mablakha rida ou hatta yarda wa iza radiya wa adada mâ zakara o bihi khalkhou ô fi diamihi mâ mada wa adada mahoum zakiro hou fima bakhhiya fî koulli sanatine wa chahrine wa dioumouhatine wa yawmine walaylatine wa sâ atine mina sahati wa châmine wa nafsassine mina lanfassi wa abadine minal âbâdi mine adadine ilâ abadine abadid dounya wa abdadi lâkhirati wa absaramine zâlika la yane khatihou awalouhô. A la yane fadou âkhirou o allahouma salli ala sayidina Mouhamadine wa hala ali sayidina Mouhamadine wa add hâfa add hâfi sâlika ».',
    category: 'salawat',
  ),
  InvocationEntry(
    title: 'Tasbihâtes',
    text: 'Un véridique avait une fois vu en songe un autre véridique qui, lui était mort. Le premier demande au second ce qu’il a de plus précieux là-bas (dans l’autre monde). Et le second de lui répondre les « Tasbihâtes » nous les avons trouvés parmi les grades très élevés chez le Tout Puissant, c’est la raison pour laquelle nous les avons ajoutés aux prières à dire :',
    category: 'salawat',
  ),
  InvocationEntry(
    title: 'Salawatou lahi wa malamalahi katifi ikatohi wa ane biya i…',
    text: '« Salawatou lahi wa malamalahi katifi ikatohi wa ane biya ihi wa rassoulihi wa diamihi khalkhihi ala sayidina Mouhamadine wa ala ali sayidina Mouhamadine wa alayhi wa alayhimou salamou wa mahratou lahi wa barkatouhô ».',
    category: 'salawat',
  ),
  InvocationEntry(
    title: 'Allahouma salli wa salim wa barik ala sayidina wa mawlâna…',
    text: 'Celui qui dit cette prière (10 fois) par jour et (100 fois) chaque vendredi fera partie des suivants du prophète (PSL) le jour du jugement dernier, le Prophète en personne le conduira de sa main au paradis. - « Allahouma salli wa salim wa barik ala sayidina wa mawlâna mouhamadine annabiyil loumiyil habibil hâlil khadril hazimil dia i wa ala alihi wa sahbih ». Celui qui dit régulièrement cette prière dans la nuit du jeudi au vendredi ne serait ce qu’une seule fois, trouvera dans sa tombre le Prophète (PSL) qui l’attend pour le recevoir.',
    category: 'salawat',
  ),
  InvocationEntry(
    title: 'Allahouma salli sahlatane kâmilatane wa salim sallâmoune…',
    text: '« Allahouma salli sahlatane kâmilatane wa salim sallâmoune tâmmane ala sayidina Mouhamdine annabiyi loumyi leuzi tann halou bihil houkhadou wa tane faridiou bihil kourabou wa toukh dâbihil hawa idiou watounâlou bihi rakhailou bihiakhaibou wa ousnous kha wâtimi wa yous taskhal khamâmou bi wadjhi il karami wa ala alihi wa sahbihi fi koulli lamhatine wa nafassine hadadi koulli mahlônime laka ». Celui qui dit cette litanie après chaque prière obligatoire (11 fois) aura des chances d’acquisition de biens. Il aura un daradia (grade) élevé auprès de Dieu, en outre, il bénéficiera de beaucoup de bénédiction.',
    category: 'salawat',
  ),
  InvocationEntry(
    title: 'Bismil lahi rahmâni rahîmi lâhi laha ila lahou Mouhamadou…',
    text: '« Bismil lahi rahmâni rahîmi lâhi laha ila lahou Mouhamadoune rassôloulâhi fi koulli lamhatine wa na fassine adada mâ wassiha ô ilmoul lâhi allahouma iniya as salouka bi nouri wadjhil lahil azimil leuzi mala aar kâna archi labil hazimi wa khâmata bihî hawa limoul lahil ihazimi antou saliya ala saydina wa mawlâna mouhamadine zil khoulohil hazimi wal khadril hazîmou wa ala âli nabiyi lakhil azîmi bikhadri azamati zâtilâhil hazimi fi koulli lamhatine wanafassine adada mâfi hilmil lahil. Hazimi salâtane dâimatane bidawâmi lahil hazimi takhzîmane li akhika yâ mawlana yâ Mouhamadou yâzal khoulôhil hazimi wa salime aleyhi wa ala alihi misla zâlika wadjmah bayni wa bayna hô kamâ diamahta bayna rouhi wa nafsi zâhirane wa bâtinane yahâ zatane wa manâ mane wadjhal houyâ rabi rôhane lizâtî mine diamîhil woudioni fid dounya khablal lâkhirati yâ hazimi astakhfirou lahal azimal leuzi lâhi laha ila houwa hayal khayôma khafaraz zounobi zal dialali wa likrami wa atô bouilayhi mine diamihil mahâssi koulli hâ waz zounôbi wal âssâmi wamil koulli zanbine aznabtouhô amdane wa khataane zâhirane wa bâtinane khawlane wa fihlane fî diamîbi arakâti wa zakanâti wa khatarâti wa anne fâssi koulli khâ dâ imane abadane sarmadane mina zeunbi leuzi ahlamou wa mina zeunbi leuzi la ahlamou adada mâ ahâtabihil hilmou wa euhsââ ». Cette prière est plus importante que beaucoup d’autres prières car elle rassemble en elle des invocations à Dieu, des invocations au Prophètes (PSL) et des repentirs, celui qui la dit toujours, c’est le Prophète en personne qui l’éduquera (Tarbiya). Il n’est pas possible de citer toutes les prières, il suffit d’en choisir une ; de la dire régulièrement et dans des conditions de pureté absolue avec tout le sérieux nécessaire, on en tirera beaucoup de profits dans ce monde et dans l’autre. « Wâ lâhou halla mânakhôlou wakîlone wal lâhou yakhtasou birahmatihî mine yachâ-ou lâhou zoul fadhil hazimi. Soubhana rabbika rabbil hizati ama yassifouna wa salamoune allal moursalina wal hamdoulilahi rabbil hâlaminâ',
    category: 'salawat',
  ),
];
