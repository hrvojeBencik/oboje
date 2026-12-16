import 'text_fold.dart';

/// Words people write on shopping lists, in the languages the app ships in
/// plus Serbian (ekavian and ijekavian). Used to pick between the readings
/// of a handwritten line and to repair a misread letter or two; it never
/// adds or removes items. Matching is on [foldForMatching], so "secer",
/// "šećer" and "ШЕЋЕР" all find "šećer".
abstract final class GroceryLexicon {
  /// Folded word -> the word as it is spelled.
  static final Map<String, String> words = _build();

  /// Folded words grouped by length, for the fuzzy search.
  static final Map<int, List<String>> byLength = _group();

  static Map<String, String> _build() {
    final Map<String, String> out = <String, String>{};
    for (final String list in <String>[
      _sr,
      _hr,
      _en,
      _de,
      _es,
      _it,
      _fr,
      _pt,
      _tr,
    ]) {
      for (final String word in list.split(RegExp(r'\s+'))) {
        if (word.isEmpty) continue;
        // The first spelling wins: Serbian and Croatian come first, so their
        // diacritics are what a bare "secer" is restored to.
        out.putIfAbsent(foldForMatching(word), () => word);
      }
    }
    return out;
  }

  static Map<int, List<String>> _group() {
    final Map<int, List<String>> out = <int, List<String>>{};
    for (final String key in words.keys) {
      (out[key.length] ??= <String>[]).add(key);
    }
    return out;
  }
}

// Serbian (Latin, ekavian), with the forms lists use most: "2 kg brašna".
const String _sr = '''
mleko mleka mlečni jaja jaje hleb hleba lepinja kifla kifle pecivo peciva
burek pita pite sir sira kajmak pavlaka pavlake kisela jogurt jogurta
kefir mileram puter putera margarin maslac maslaca šećer šećera so soli
brašno brašna ulje ulja sirće sirćeta kafa kafe čaj čaja kakao med meda
džem džema pekmez eurokrem nutela čokolada čokolade keks keksa
plazma napolitanke smoki čips grisine kokice bombone žvake sladoled
pirinač pirinča riža testenina testenine špagete makarone
pasulj pasulja boranija grašak graška sočivo kukuruz
krompir krompira luk luka beli crni crveni mladi šargarepa šargarepe
paradajz paradajza krastavac krastavci krastavce paprika paprike
kupus kupusa zelena salata salate spanać tikvice tikvica patlidžan
brokoli karfiol pečurke šampinjoni peršun mirođija bosiljak
celer rotkvice cvekla praziluk đumbir limun limuna limete
jabuke jabuka kruške kruška banane banana pomorandže pomorandža
mandarine grožđe jagode maline borovnice trešnje višnje šljive
breskve kajsije lubenica dinja kivi ananas avokado smokve orasi
lešnici bademi kikiriki suvo grožđe urme semenke
meso mesa piletina piletine pileće pileći pile batak bataci karabataci
krilca prsa svinjetina svinjsko junetina juneće teletina govedina
mleveno mlevenog mleveno kobasice kobasica viršle viršla slanina
pršuta šunka šunke salama salame kulen čajna pečenica pašteta paštete
riba ribe tunjevina tuna sardine skuša losos oslić lignje škampi
jaja kokošija prezle kvasac prašak pecivo vanilin šlag pudding puding
cimet biber vegeta začin začini origano aleva senf majonez kečap
ajvar kiseli krastavčići masline sos pelat koncentrat supa supe
kocka kocke voda vode kisela mineralna sok sokova pivo piva vino vina
rakija koka kola fanta sprajt cedevita limunada
toalet papir papira salvete maramice ubrus deterdžent deterdženta
omekšivač prašak sapun sapuna šampon šampona regenerator pasta zube
četkica četkice dezodorans krema uloške ulošci pelene vlažne
kese kesa folija alu sunđer sunđeri spužva rukavice sijalica baterije
hrana mačke psa pesak granule konzerva konzerve
''';

// Croatian (and ijekavian Serbian) where it differs.
const String _hr = '''
mlijeko mlijeka kruh kruha krumpir krumpira rajčica rajčice
mrkva mrkve vrhnje vrhnja jabuke kava kave tjestenina tjestenine
špinat cikla poriluk luk češnjak češnjaka grah graha kukuruza
piletina puretina svinjetina junetina mljeveno mljevenog
kobasice hrenovke šunka sir kiselo slatko vrhnje jaja
ocat octa šećer brašno ulje sol papar papra začin
naranče naranča mandarine grožđe breskve marelice šljive
lubenica dinja kruške trešnje višnje jagode maline borovnice
salata krastavci paprike tikvice patlidžan blitva kupus kelj
sok sokovi pivo piva vino vode mineralna gazirana
pelene maramice ubrus spužve vrećice vrećica toaletni
deterdžent omekšivač sapun šampon pasta četkica
''';

const String _en = '''
milk eggs egg bread butter cheese yogurt yoghurt cream sour flour sugar salt
pepper oil olive vinegar coffee tea cocoa honey jam peanut nutella
chocolate cookies biscuits crackers chips crisps popcorn cereal oats
oatmeal granola muesli rice pasta spaghetti noodles beans lentils peas
corn potatoes potato onions onion garlic carrots carrot tomatoes tomato
cucumber cucumbers peppers pepper lettuce salad spinach zucchini
eggplant broccoli cauliflower mushrooms parsley dill basil celery
ginger lemon lemons lime limes apples apple pears bananas banana
oranges orange grapes strawberries raspberries blueberries cherries
plums peaches apricots watermelon melon kiwi pineapple avocado avocados
nuts walnuts almonds hazelnuts peanuts raisins dates seeds chicken
breast thighs wings turkey pork beef ground mince minced steak sausages
sausage bacon ham salami prosciutto fish tuna salmon sardines shrimp
yeast baking powder soda vanilla whipping cinnamon paprika oregano
mustard mayo mayonnaise ketchup sauce tomato paste soup stock broth
water sparkling juice beer wine soda cola lemonade
toilet paper towels napkins tissues detergent softener dish soap
dishwasher tablets shampoo conditioner toothpaste toothbrush deodorant
lotion pads diapers wipes bags foil cling film sponges gloves bulbs
batteries food litter cat dog bread rolls bagels tortillas wraps
frozen pizza fries ice icecream tofu hummus
''';

const String _de = '''
milch eier brot butter käse joghurt sahne mehl zucker salz pfeffer öl
essig kaffee tee honig marmelade schokolade kekse nudeln reis kartoffeln
zwiebeln knoblauch karotten möhren tomaten gurken paprika salat spinat
pilze äpfel birnen bananen orangen zitronen trauben erdbeeren hähnchen
hackfleisch wurst schinken fisch wasser saft bier wein klopapier
spülmittel waschmittel zahnpasta windeln brötchen quark senf
''';

const String _es = '''
leche huevos pan mantequilla queso yogur nata harina azúcar sal pimienta
aceite vinagre café té miel mermelada chocolate galletas arroz pasta
patatas cebollas ajo zanahorias tomates pepinos pimientos lechuga
manzanas plátanos naranjas limones uvas fresas pollo carne picada
jamón pescado atún agua zumo cerveza vino papel higiénico detergente
''';

const String _it = '''
latte uova pane burro formaggio yogurt panna farina zucchero sale pepe
olio aceto caffè tè miele marmellata cioccolato biscotti riso pasta
patate cipolle aglio carote pomodori cetrioli peperoni insalata
mele pere banane arance limoni uva fragole pollo carne macinata
prosciutto pesce tonno acqua succo birra vino carta igienica detersivo
''';

const String _fr = '''
lait oeufs œufs pain beurre fromage yaourt crème farine sucre sel poivre
huile vinaigre café thé miel confiture chocolat biscuits riz pâtes
pommes terre oignons ail carottes tomates concombres poivrons salade
poires bananes oranges citrons raisins fraises poulet viande hachée
jambon poisson thon eau jus bière vin papier toilette lessive
''';

const String _pt = '''
leite ovos pão manteiga queijo iogurte creme farinha açúcar sal pimenta
azeite óleo vinagre café chá mel geleia chocolate bolachas biscoitos
arroz macarrão batatas cebolas alho cenouras tomates pepinos alface
maçãs peras bananas laranjas limões uvas morangos frango carne moída
presunto peixe atum água suco cerveja vinho papel higiênico sabão
''';

const String _tr = '''
süt yumurta ekmek tereyağı peynir yoğurt kaymak un şeker tuz biber yağ
sirke kahve çay bal reçel çikolata bisküvi pirinç makarna patates
soğan sarımsak havuç domates salatalık marul elma armut muz portakal
limon üzüm çilek tavuk kıyma sucuk balık ton su meyve suyu bira şarap
tuvalet kağıdı deterjan
''';
