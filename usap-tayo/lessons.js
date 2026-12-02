// Usap Tayo solo lessons: short, themed, for someone who knows the basics.
// items: [Tagalog, English, optional note]. build: sentences for the word-order quiz.
window.USAP_LESSONS = [
  { id:"pronouns", title:"Who's who", sub:"Pronouns",
    intro:"Tagalog has one word for he and she: siya. Ka is the short form of ikaw and comes after the first word of a sentence. There are two words for we: tayo includes the person you're talking to, kami leaves them out.",
    items:[["ako","I, me"],["ikaw","you"],["ka","you (short form, after a word)"],["siya","he or she"],["tayo","we (you and me)"],["kami","we (not you)"],["kayo","you all; also polite \"you\""],["sila","they"]],
    build:[["Pagod ako.","I'm tired."],["Masaya siya.","She's happy."],["Gutom ka ba?","Are you hungry?"],["Nandito na sila.","They're here now."]] },

  { id:"mine", title:"Mine and yours", sub:"Possessives",
    intro:"To say my or your, put the word after the thing: bahay ko is my house, pangalan mo is your name. It works the same for every person.",
    items:[["ko","my"],["mo","your"],["niya","his or her"],["natin","our (yours and mine)"],["namin","our (not yours)"],["ninyo","your (plural or polite)"],["nila","their"],["bahay ko","my house"]],
    build:[["Ano ang pangalan mo?","What's your name?"],["Ito ang bahay namin.","This is our house."],["Nasaan ang susi ko?","Where's my key?"]] },

  { id:"questions", title:"Asking questions", sub:"Question words",
    intro:"Put ba after the first word to make a yes or no question: Gutom ka ba? Use saan for where someone is going, and nasaan for where something is.",
    items:[["Ano","What"],["Sino","Who"],["Saan","Where (going, happening)"],["Nasaan","Where is"],["Kailan","When"],["Bakit","Why"],["Paano","How"],["Magkano","How much (money)"]],
    build:[["Saan ka pupunta?","Where are you going?"],["Bakit ka malungkot?","Why are you sad?"],["Kailan tayo kakain?","When will we eat?"]] },

  { id:"um", title:"Ate, eating, will eat", sub:"-um- verbs",
    intro:"Tagalog verbs show whether something is done, happening, or coming up. For kain (eat): kumain is ate, kumakain is eating, kakain is will eat. The um slips in after the first letter, and repeating the first syllable means it isn't finished.",
    items:[["kumain","ate"],["kumakain","is eating"],["kakain","will eat"],["uminom","drank"],["umiinom","is drinking"],["iinom","will drink"],["pumunta","went"],["pupunta","will go"]],
    build:[["Kumain na ako.","I already ate."],["Umiinom siya ng kape.","She's drinking coffee."],["Pupunta kami sa Maynila.","We're going to Manila."]] },

  { id:"mag", title:"Cooking and cleaning", sub:"mag- verbs",
    intro:"Mag- verbs follow their own pattern. Magluto (to cook): nagluto is cooked, nagluluto is cooking, magluluto is will cook. Mag- becomes nag- once it has started.",
    items:[["nagluto","cooked"],["nagluluto","is cooking"],["magluluto","will cook"],["naglaba","did laundry"],["naglilinis","is cleaning"],["maglalaro","will play"],["nag-aral","studied"],["nag-aaral","is studying"]],
    build:[["Nagluluto si Nanay.","Mom is cooking."],["Nag-aaral ako ng Tagalog.","I'm studying Tagalog."],["Maglalaro sila mamaya.","They'll play later."]] },

  { id:"want", title:"Want, need, can", sub:"Gusto, ayaw, kailangan, puwede",
    intro:"Gusto (want, like), ayaw (don't want), kailangan (need) and puwede (can, may) come first. Then the person, then the thing with ng, or a verb.",
    items:[["Gusto ko ...","I want / I like ..."],["Ayoko ...","I don't want ... (short for ayaw ko)"],["Kailangan ko ...","I need ..."],["Puwede ba ...?","Can I / may I ...?"],["Gusto mo ba ...?","Do you want ...?"],["Gusto kong kumain.","I want to eat."],["Puwede bang pakiulit?","Could you say it again?"]],
    build:[["Gusto ko ng kape.","I want coffee."],["Ayoko ng maanghang.","I don't like spicy food."],["Kailangan kong matulog.","I need to sleep."],["Puwede ba akong sumama?","Can I come along?"]] },

  { id:"describe", title:"So good!", sub:"Describing things",
    intro:"Most describing words start with ma-: maganda (beautiful). Drop the ma- and add ang to exclaim: Ang ganda! Napaka- means very. Mas ... kaysa means more ... than.",
    items:[["maganda","beautiful"],["Ang ganda!","So beautiful!"],["napakaganda","very beautiful"],["masarap","delicious"],["Ang sarap!","So good!"],["mainit","hot"],["malamig","cold"],["mas malaki kaysa","bigger than"]],
    build:[["Ang init ngayon!","It's so hot today!"],["Napakasarap ng adobo.","The adobo is very delicious."],["Mas malamig dito kaysa sa Maynila.","It's colder here than in Manila."]] },

  { id:"napa", title:"Already and still", sub:"Na and pa",
    intro:"Two tiny words that do a lot. Na means already or now. Pa means still, yet, or more.",
    items:[["Kumain na ako.","I already ate."],["Hindi pa ako kumakain.","I haven't eaten yet."],["Tara na!","Let's go now!"],["Isa pa.","One more."],["Gising pa siya.","She's still awake."],["Wala na.","There's none left."],["Ayoko na.","I don't want any more."],["Sandali pa.","A little longer."]],
    build:[["Tulog na sila.","They're asleep now."],["Hindi pa tapos.","It's not finished yet."],["Gusto ko pa.","I want more."]] },

  { id:"may", title:"Have and don't have", sub:"May and wala",
    intro:"May (or mayroon) means there is, or someone has. Wala means there isn't, or someone doesn't have. No verb for to be or to have needed.",
    items:[["May kape ba?","Is there coffee?"],["Mayroon.","There is. / Yes, there is."],["Wala.","There isn't. / None."],["May anak sila.","They have a child."],["Wala akong pera.","I have no money."],["May tanong ako.","I have a question."],["Walang tao.","Nobody's there."]],
    build:[["May pasalubong ako.","I brought you a gift."],["Wala na tayong gatas.","We're out of milk."],["May tanong ako.","I have a question."]] },

  { id:"po", title:"Talking to his family", sub:"Being polite",
    intro:"With elders, add po to what you say, and say opo for yes. Use kayo instead of ikaw or ka to show respect, even to one person.",
    items:[["Opo","Yes (polite)"],["Hindi po","No (polite)"],["Salamat po","Thank you (polite)"],["Kumusta po kayo?","How are you? (polite)"],["Mano po","Said while touching an elder's hand to your forehead"],["Pasensya na po","Sorry (polite)"],["Kain po tayo","Please, let's eat (polite invitation)"],["Ingat po kayo","Take care (polite)"]],
    build:[["Salamat po sa pagkain.","Thank you for the food."],["Kumusta po kayo?","How are you?"],["Busog na po ako.","I'm full."]] },

  { id:"days", title:"Days and plans", sub:"Days of the week",
    intro:"The days come from Spanish. Linggo means both Sunday and week. Sa means on: sa Sabado is on Saturday.",
    items:[["Lunes","Monday"],["Martes","Tuesday"],["Miyerkules","Wednesday"],["Huwebes","Thursday"],["Biyernes","Friday"],["Sabado","Saturday"],["Linggo","Sunday; also week"],["kahapon","yesterday"],["bukas","tomorrow"],["mamaya","later today"]],
    build:[["Sa Sabado tayo pupunta.","We'll go on Saturday."],["Nagluto ako kahapon.","I cooked yesterday."],["Bukas na lang.","Let's just do it tomorrow."]] },

  { id:"linkers", title:"Good morning, kind person", sub:"Linking words with na and -ng",
    intro:"Describing words link to nouns with na, or with -ng when the word ends in a vowel: mabait na tao (kind person), magandang umaga (good morning). Either word can come first.",
    items:[["magandang umaga","good morning"],["magandang gabi","good evening"],["mabait na tao","kind person"],["malaking bahay","big house"],["masarap na pagkain","delicious food"],["mainit na kape","hot coffee"],["batang masaya","happy child"]],
    build:[["Gusto ko ng mainit na kape.","I want hot coffee."],["Mabait na tao si Lola.","Lola is a kind person."],["Malaking bahay iyan.","That's a big house."]] }
];
