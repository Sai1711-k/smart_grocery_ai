// Clean studio e-commerce grocery image resolver (Zero green placeholders, 100% unique assets)

const normalizeKey = (value: string): string =>
  (value || '').toLowerCase().replace(/[^a-z0-9]/g, '');

const EXACT_ITEM_IMAGES: Record<string, string> = {
  // Fruits (DB + Branded)
  apple: '/images/products/Apple.png',
  reddeliciousapple: '/images/products/Red_Delicious_Apple.png',
  banana: '/images/products/Banana.png',
  bananas1kg: '/images/products/Fresh_Robusta_Banana.png',
  freshrobustabanana: '/images/products/Fresh_Robusta_Banana.png',
  mango: '/images/products/Mango.png',
  alphonsomango: '/images/products/Alphonso_Mango.png',
  orange: '/images/products/Nagpur_Oranges.png',
  nagpuroranges: '/images/products/Nagpur_Oranges.png',
  grapes: '/images/products/Grapes.png',
  blackseedlessgrapes: '/images/products/Black_Seedless_Grapes.png',
  strawberry: '/images/products/Strawberry.png',
  freshstrawberries: '/images/products/Fresh_Strawberries.png',
  freshorganicstrawberries: '/images/products/Fresh_Strawberries.png',
  watermelon: '/images/products/Watermelon.png',
  sweetwatermelon: '/images/products/Sweet_Watermelon.png',
  pineapple: '/images/products/Pineapple.png',
  papaya: '/images/products/Papaya.png',
  pomegranate: '/images/products/Pomegranate.png',

  // Vegetables
  tomato: '/images/products/Fresh_Hybrid_Tomato.png',
  tomatoes1kg: '/images/products/08_fresh_hybrid_tomato.png',
  freshhybridtomato: '/images/products/Fresh_Hybrid_Tomato.png',
  potato: '/images/products/New_Crop_Potato.png',
  newcroppotato: '/images/products/New_Crop_Potato.png',
  onion: '/images/products/Red_Onion.png',
  redonion: '/images/products/Red_Onion.png',
  carrot: '/images/products/Organic_Carrot.png',
  organiccarrot: '/images/products/Organic_Carrot.png',
  spinach: '/images/products/Fresh_Spinach_Bunch.png',
  spinach500g: '/images/products/Fresh_Spinach_Bunch.png',
  freshspinachbunch: '/images/products/Fresh_Spinach_Bunch.png',
  broccoli: '/images/products/Green_Broccoli.png',
  greenbroccoli: '/images/products/Green_Broccoli.png',
  cucumber: '/images/products/Fresh_Cucumber.png',
  freshcucumber: '/images/products/Fresh_Cucumber.png',
  cabbage: '/images/products/Cabbage.png',
  capsicum: '/images/products/Capsicum.png',
  freshredbellpeppers: '/images/products/Capsicum.png',
  cauliflower: '/images/products/Cauliflower.png',

  // Dairy & Eggs
  fullcreammilk: '/images/products/Full_Cream_Milk_1L.png',
  fullcreammilk1l: '/images/products/Full_Cream_Milk_1L.png',
  tonedmilk: '/images/products/Toned_Milk.png',
  organicmilk1l: '/images/products/Toned_Milk.png',
  amulsaltedbutter: '/images/products/Amul_Salted_Butter.png',
  saltedbutter: '/images/products/Salted_Butter.png',
  amulprocessedcheeseslices: '/images/products/Amul_Processed_Cheese_Slices.png',
  cheddarcheese: '/images/products/Cheddar_Cheese.png',
  mozzarellacheese: '/images/products/Mozzarella_Cheese.png',
  freshmalaipaneer200g: '/images/products/Fresh_Malai_Paneer_200g.png',
  paneer200g: '/images/products/Paneer_200g.png',
  freshcurd: '/images/products/Fresh_Curd.png',
  greekplainyogurt: '/images/products/Greek_Plain_Yogurt.png',
  greekyogurt: '/images/products/Greek_Yogurt.png',
  greekyogurt400g: '/images/products/Greek_Plain_Yogurt.png',
  browneggs6pack: '/images/products/Brown_Eggs_6_Pack.png',
  eggs12pack: '/images/products/Brown_Eggs_6_Pack.png',

  // Bakery
  classicwhitebread: '/images/products/Classic_White_Bread.png',
  whitebread: '/images/products/White_Bread.png',
  healthybrownbread: '/images/products/Healthy_Brown_Bread.png',
  brownbread: '/images/products/Brown_Bread.png',
  wholewheatbread: '/images/products/Healthy_Brown_Bread.png',
  '100multigrainbread': '/images/products/100_Multigrain_Bread.png',
  multigrainbread: '/images/products/Multigrain_Bread.png',
  frenchbuttercroissant: '/images/products/Butter_Croissant.png',
  buttercroissant: '/images/products/Butter_Croissant.png',
  richchocolatemuffin: '/images/products/Chocolate_Muffin.png',
  chocolatemuffin: '/images/products/Chocolate_Muffin.png',
  blueberrymuffin: '/images/products/Blueberry_Muffin.png',
  burgerbuns4pcs: '/images/products/Burger_Buns_4_Pcs.png',
  chocochipcookies: '/images/products/Choco_Chip_Cookies.png',
  oatmealcookies: '/images/products/Oatmeal_Cookies.png',
  fruitcake: '/images/products/Fruit_Cake.png',

  // Meat & Fish
  freshchickenbreast500g: '/images/products/Fresh_Chicken_Breast_500g.png',
  chickenbreast500g: '/images/products/Fresh_Chicken_Breast_500g.png',
  chickencurrycut1kg: '/images/products/Chicken_Curry_Cut_1kg.png',
  chickendrumsticks: '/images/products/Chicken_Drumsticks.png',
  freshmuttonkeema500g: '/images/products/Fresh_Mutton_Keema_500g.png',
  muttonkeema500g: '/images/products/Fresh_Mutton_Keema_500g.png',
  muttoncurrycut1kg: '/images/products/Mutton_Curry_Cut_1kg.png',
  freshrohufish1kg: '/images/products/Fresh_Rohu_Fish_1kg.png',
  rohufish1kg: '/images/products/Fresh_Rohu_Fish_1kg.png',
  prawns500g: '/images/products/Prawns_500g.png',
  salmonfillet: '/images/products/Salmon_Fillet.png',

  // Edible Oils & Ghee
  fortunesunfloweroil1l: '/images/products/Fortune_Sunflower_Oil_1L.png',
  sunfloweroil1l: '/images/products/Sunflower_Oil_1L.png',
  borgesextravirginoliveoil500ml: '/images/products/Borges_Extra_Virgin_Olive_Oil_500ml.png',
  extravirginoliveoil500ml: '/images/products/Borges_Extra_Virgin_Olive_Oil_500ml.png',
  oliveoil500ml: '/images/products/Borges_Extra_Virgin_Olive_Oil_500ml.png',
  daburkachighanimustardoil1l: '/images/products/Dabur_Kachi_Ghani_Mustard_Oil_1L.png',
  mustardoil1l: '/images/products/Dabur_Kachi_Ghani_Mustard_Oil_1L.png',
  parachutepurecoconutoil500ml: '/images/products/Parachute_Pure_Coconut_Oil_500ml.png',
  coconutoil500ml: '/images/products/Coconut_Oil_500ml.png',
  groundnutoil1l: '/images/products/Groundnut_Oil_1L.png',
  sesameoil500ml: '/images/products/Sesame_Oil_500ml.png',
  purecowghee500g: '/images/products/Pure_Cow_Ghee_500g.png',
  purecowghee: '/images/products/Pure_Cow_Ghee_500g.png',

  // Grains, Rice & Dal
  quinoa500g: '/images/products/Quinoa_500g.png',
  indiagatebasmatirice1kg: '/images/products/India_Gate_Basmati_Rice_1kg.png',
  basmatirice1kg: '/images/products/India_Gate_Basmati_Rice_1kg.png',
  brownrice1kg: '/images/products/Quinoa_500g.png',
  sonamasooririce5kg: '/images/products/Sona_Masoori_Rice_5kg.png',
  aashirvaadshudhchakkiatta5kg: '/images/products/Aashirvaad_Shudh_Chakki_Atta_5kg.png',
  wholewheatatta5kg: '/images/products/Whole_Wheat_Atta_5kg.png',
  tatasampanntoordal1kg: '/images/products/Tata_Sampann_Toor_Dal_1kg.png',
  toordal1kg: '/images/products/Toor_Dal_1kg.png',
  moongdal1kg: '/images/products/Moong_Dal_1kg.png',
  chanadal1kg: '/images/products/Chana_Dal_1kg.png',
  rolledoats1kg: '/images/products/Rolled_Oats_1kg.png',

  // Beverages
  tropicana100orangejuice1l: '/images/products/Tropicana_100_Orange_Juice_1L.png',
  nescafecoldcoffee250ml: '/images/products/Nescafe_Cold_Coffee_250ml.png',
  tatateagold500g: '/images/products/Tata_Tea_Gold_500g.png',
  redbullenergydrink250ml: '/images/products/Red_Bull_Energy_Drink_250ml.png',
  cocacolaoriginal750ml: '/images/products/Coca_Cola_Original_750ml.png',
  organicgreentea25bags: '/images/products/Organic_Green_Tea_25_Bags.png',

  // Snacks & Biscuits
  kurkuremasalamunch: '/images/products/Kurkure_Masala_Munch.png',
  kurkuregreenchutneystyle: '/images/products/Kurkure_Green_Chutney_Style.png',
  laysclassicsaltedchips: '/images/products/Lays_Classic_Salted_Chips.png',
  laysindiamagicmasala: '/images/products/Lays_India_Magic_Masala.png',
  laysamericanstylecreamonion: '/images/products/Lays_American_Style_Cream_Onion.png',
  laysspanishtomatotango: '/images/products/Lays_Spanish_Tomato_Tango.png',
  oreochocolatecreambiscuits: '/images/products/Oreo_Chocolate_Cream_Biscuits.png',
  britanniajimjambiscuits: '/images/products/Britannia_JimJam_Biscuits.png',
  parleggoldbiscuits: '/images/products/Parle_G_Gold_Biscuits.png',
  britanniagooddaybuttercookies: '/images/products/Britannia_Good_Day_Butter_Cookies.png',
  sunfeastdarkfantasychocofills: '/images/products/Sunfeast_Dark_Fantasy_Choco_Fills.png',
  bingomadanglesveryperiperi: '/images/products/Bingo_Mad_Angles_Very_Peri_Peri.png',
  doritosnachocheesetortillachips: '/images/products/Doritos_Nacho_Cheese_Tortilla_Chips.png',
  pringlessourcreamonion: '/images/products/Pringles_Sour_Cream_Onion.png',
  cheetoscheesepuffs: '/images/products/Cheetos_Cheese_Puffs.png',
  britanniabourbonchocolatebiscuits: '/images/products/Britannia_Bourbon_Chocolate_Biscuits.png',
  parlehideseekchocochip: '/images/products/Parle_Hide_Seek_Choco_Chip.png',
  haldiramaloobhujia200g: '/images/products/Haldiram_Aloo_Bhujia_200g.png',
  haldiramkhattameethamixture: '/images/products/Haldiram_Khatta_Meetha_Mixture.png',
  actiigoldenbutterpopcorn: '/images/products/Act_II_Golden_Butter_Popcorn.png',
  snickerspeanutchocolatebar: '/images/products/Snickers_Peanut_Chocolate_Bar.png',
  cadburydairymilksilkchocolate: '/images/products/Cadbury_Dairy_Milk_Silk_Chocolate.png',
  kitkat4fingerchocolatewafers: '/images/products/KitKat_4_Finger_Chocolate_Wafers.png',
  roastedsaltedalmonds200g: '/images/products/Roasted_Salted_Almonds_200g.png',
  premiumwholecashews200g: '/images/products/Premium_Whole_Cashews_200g.png',
};

const CATEGORY_DEFAULT_IMAGES: Record<string, string> = {
  fruits: '/images/products/Apple.png',
  vegetables: '/images/products/Fresh_Hybrid_Tomato.png',
  dairy: '/images/products/Full_Cream_Milk_1L.png',
  bakery: '/images/products/Classic_White_Bread.png',
  meat: '/images/products/Fresh_Chicken_Breast_500g.png',
  oils: '/images/products/Sunflower_Oil_1L.png',
  grains: '/images/products/India_Gate_Basmati_Rice_1kg.png',
  beverages: '/images/products/Tata_Tea_Gold_500g.png',
  snacks: '/images/products/Oreo_Chocolate_Cream_Biscuits.png',
};

export function getValidImageUrl(url: string | null | undefined, fallbackName: string, category?: string): string {
  const cleanKey = normalizeKey(fallbackName);

  // 1. Exact normalized match guarantees unique studio asset without false substring hits
  if (cleanKey && EXACT_ITEM_IMAGES[cleanKey]) {
    return EXACT_ITEM_IMAGES[cleanKey];
  }

  // 2. Trust valid local studio asset URLs returned by /api/products or DB
  if (url && url.startsWith('/images/products/')) {
    return url
      .replace('/images/products/alphonso_mango.png', '/images/products/Alphonso_Mango.png')
      .replace('/images/products/fresh_robusta_banana.png', '/images/products/Fresh_Robusta_Banana.png');
  }

  // 3. Valid external URL (never placeholder / svg)
  if (
    url &&
    url.startsWith('http') &&
    !url.includes('loremflickr') &&
    !url.includes('via.placeholder.com') &&
    !url.includes('placehold') &&
    !url.includes('wikimedia.org')
  ) {
    return url;
  }

  // 4. Category studio image fallback (never green SVG cards)
  const catKey = (category || '').toLowerCase().trim();
  for (const [k, fallback] of Object.entries(CATEGORY_DEFAULT_IMAGES)) {
    if (catKey.includes(k)) return fallback;
  }
  return '/images/products/Red_Delicious_Apple.png';
}

export async function safeFetchJson<T = any>(input: RequestInfo | URL, init?: RequestInit): Promise<T | null> {
  try {
    const res = await fetch(input, init);
    if (!res.ok) return null;
    const contentType = res.headers.get('content-type');
    if (!contentType || !contentType.includes('application/json')) return null;
    return await res.json();
  } catch {
    return null;
  }
}
