import 'package:cloud_firestore/cloud_firestore.dart';

class GameSeeder {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  // ✅ 50 ITEMS FOR NEED VS WANT
  final List<Map<String, String>> _needWantItems = [
    // --- NEEDS (25) ---
    {'name': 'Water', 'category': 'Need', 'icon': '💧'},
    {'name': 'Groceries', 'category': 'Need', 'icon': '🥦'},
    {'name': 'Electricity', 'category': 'Need', 'icon': '⚡'},
    {'name': 'Rent', 'category': 'Need', 'icon': '🏠'},
    {'name': 'Medicine', 'category': 'Need', 'icon': '💊'},
    {'name': 'Internet', 'category': 'Need', 'icon': '🌐'},
    {'name': 'Bus Fare', 'category': 'Need', 'icon': '🚌'},
    {'name': 'School Fees', 'category': 'Need', 'icon': '🎒'},
    {'name': 'Toothpaste', 'category': 'Need', 'icon': '🪥'},
    {'name': 'Soap', 'category': 'Need', 'icon': '🧼'},
    {'name': 'Rice', 'category': 'Need', 'icon': '🍚'},
    {'name': 'Vegetables', 'category': 'Need', 'icon': '🥕'},
    {'name': 'Phone Bill', 'category': 'Need', 'icon': '📞'},
    {'name': 'Insurance', 'category': 'Need', 'icon': '🛡️'},
    {'name': 'Shoes', 'category': 'Need', 'icon': '👟'}, // Basic shoes
    {'name': 'Uniform', 'category': 'Need', 'icon': '👔'},
    {'name': 'Textbooks', 'category': 'Need', 'icon': '📚'},
    {'name': 'Repair Kit', 'category': 'Need', 'icon': '🔧'},
    {'name': 'Doctor Visit', 'category': 'Need', 'icon': '🩺'},
    {'name': 'Glasses', 'category': 'Need', 'icon': '👓'},
    {'name': 'Toilet Paper', 'category': 'Need', 'icon': '🧻'},
    {'name': 'Laptop (Work)', 'category': 'Need', 'icon': '💻'},
    {'name': 'Blanket', 'category': 'Need', 'icon': '🛌'},
    {'name': 'Cooking Oil', 'category': 'Need', 'icon': '🍳'},
    {'name': 'First Aid', 'category': 'Need', 'icon': '🩹'},

    // --- WANTS (25) ---
    {'name': 'Video Games', 'category': 'Want', 'icon': '🎮'},
    {'name': 'Designer Bag', 'category': 'Want', 'icon': '👜'},
    {'name': 'New iPhone', 'category': 'Want', 'icon': '📱'},
    {'name': 'Bubble Tea', 'category': 'Want', 'icon': '🧋'},
    {'name': 'Movie Ticket', 'category': 'Want', 'icon': '🎟️'},
    {'name': 'Fancy Dinner', 'category': 'Want', 'icon': '🍷'},
    {'name': 'Jewelry', 'category': 'Want', 'icon': '💎'},
    {'name': 'Concert', 'category': 'Want', 'icon': '🎤'},
    {'name': 'Sports Car', 'category': 'Want', 'icon': '🏎️'},
    {'name': 'Luxury Watch', 'category': 'Want', 'icon': '⌚'},
    {'name': 'Vacation', 'category': 'Want', 'icon': '✈️'},
    {'name': 'Netflix', 'category': 'Want', 'icon': '📺'},
    {'name': 'Candy', 'category': 'Want', 'icon': '🍬'},
    {'name': 'Ice Cream', 'category': 'Want', 'icon': '🍦'},
    {'name': 'New Toys', 'category': 'Want', 'icon': '🧸'},
    {'name': 'Headphones', 'category': 'Want', 'icon': '🎧'}, // High-end
    {'name': 'Skateboard', 'category': 'Want', 'icon': '🛹'},
    {'name': 'Make-up Kit', 'category': 'Want', 'icon': '💄'},
    {'name': 'Party', 'category': 'Want', 'icon': '🎉'},
    {'name': 'Pet Outfit', 'category': 'Want', 'icon': '🐕'},
    {'name': 'Drone', 'category': 'Want', 'icon': '🚁'},
    {'name': 'VR Headset', 'category': 'Want', 'icon': '🥽'},
    {'name': 'Action Figure', 'category': 'Want', 'icon': '🤖'},
    {'name': 'Guitar', 'category': 'Want', 'icon': '🎸'},
    {'name': 'Soda', 'category': 'Want', 'icon': '🥤'},
  ];

  // ✅ 50 ITEMS FOR MEMORY CHALLENGE
  final List<Map<String, String>> _memoryItems = [
    {'name': 'Apple', 'icon': '🍎'},
    {'name': 'Ball', 'icon': '⚽'},
    {'name': 'Car', 'icon': '🚗'},
    {'name': 'Dog', 'icon': '🐶'},
    {'name': 'Elephant', 'icon': '🐘'},
    {'name': 'Flower', 'icon': '🌻'},
    {'name': 'Guitar', 'icon': '🎸'},
    {'name': 'House', 'icon': '🏠'},
    {'name': 'Ice Cream', 'icon': '🍦'},
    {'name': 'Jacket', 'icon': '🧥'},
    {'name': 'Key', 'icon': '🔑'},
    {'name': 'Lion', 'icon': '🦁'},
    {'name': 'Moon', 'icon': '🌙'},
    {'name': 'Notebook', 'icon': '📓'},
    {'name': 'Orange', 'icon': '🍊'},
    {'name': 'Pizza', 'icon': '🍕'},
    {'name': 'Queen', 'icon': '👑'},
    {'name': 'Robot', 'icon': '🤖'},
    {'name': 'Sun', 'icon': '☀️'},
    {'name': 'Tree', 'icon': '🌳'},
    {'name': 'Umbrella', 'icon': '☔'},
    {'name': 'Violin', 'icon': '🎻'},
    {'name': 'Watch', 'icon': '⌚'},
    {'name': 'Xylophone', 'icon': '🎹'},
    {'name': 'Yacht', 'icon': '🛥️'},
    {'name': 'Zebra', 'icon': '🦓'},
    {'name': 'Airplane', 'icon': '✈️'},
    {'name': 'Burger', 'icon': '🍔'},
    {'name': 'Cat', 'icon': '🐱'},
    {'name': 'Drum', 'icon': '🥁'},
    {'name': 'Egg', 'icon': '🥚'},
    {'name': 'Fish', 'icon': '🐟'},
    {'name': 'Ghost', 'icon': '👻'},
    {'name': 'Hat', 'icon': '🎩'},
    {'name': 'Igloo', 'icon': '❄️'},
    {'name': 'Jellyfish', 'icon': '🪼'},
    {'name': 'Kite', 'icon': '🪁'},
    {'name': 'Lemon', 'icon': '🍋'},
    {'name': 'Mouse', 'icon': '🐭'},
    {'name': 'Nest', 'icon': '🪹'},
    {'name': 'Owl', 'icon': '🦉'},
    {'name': 'Pencil', 'icon': '✏️'},
    {'name': 'Rocket', 'icon': '🚀'},
    {'name': 'Snake', 'icon': '🐍'},
    {'name': 'Train', 'icon': '🚂'},
    {'name': 'Unicorn', 'icon': '🦄'},
    {'name': 'Volcano', 'icon': '🌋'},
    {'name': 'Whale', 'icon': '🐳'},
    {'name': 'Fox', 'icon': '🦊'},
    {'name': 'Yo-yo', 'icon': '🪀'},
  ];

  // ✅ 15 CHALLENGING BUDGET SCENARIOS (3 Options)
  final List<Map<String, dynamic>> _budgetScenarios = [
    {
      'description':
          'Your car broke down. Repairs cost RM1,500. You have RM2,000 in your Emergency Fund.',
      'options': [
        'Use the Emergency Fund to repair it immediately.',
        'Put the repair on a Credit Card (18% interest) to "save" the cash.',
        'Ignore the repair and take Grab everywhere (RM40/day).',
      ],
      'correctOptionIndex': 0,
      'feedback':
          'Emergency funds are exactly for this! Credit card interest will cost you much more in the long run.',
    },
    {
      'description':
          'You got a RM5,000 year-end bonus! You have RM4,000 in credit card debt.',
      'options': [
        'Invest the RM5,000 in stocks hoping for high returns.',
        'Pay off the RM4,000 debt instantly and save the rest.',
        'Spend it on a luxury vacation to reward yourself.',
      ],
      'correctOptionIndex': 1,
      'feedback':
          'Paying off high-interest debt is a guaranteed "return" on investment. Stocks are risky; debt interest is certain.',
    },
    {
      'description':
          'Your friend invites you to a luxury trip costing RM3,000. You only have RM1,000 savings.',
      'options': [
        'Borrow money from your parents to go.',
        'Take a personal loan to fund the trip.',
        'Politely decline and propose a cheaper local trip instead.',
      ],
      'correctOptionIndex': 2,
      'feedback':
          'Never go into debt for a vacation. True friends will understand your budget boundaries.',
    },
    {
      'description':
          'You want the latest iPhone (RM5,000). Your current phone works fine but is 3 years old.',
      'options': [
        'Buy it now using "Buy Now Pay Later" installments.',
        'Wait and save RM500/month to buy it cash in 10 months.',
        'Trade in your old phone for a slight discount and buy immediately.',
      ],
      'correctOptionIndex': 1,
      'feedback':
          'Patience pays off. By saving first, you avoid debt and might realize you don\'t actually need it later.',
    },
    {
      'description':
          'You drink branded coffee every morning (RM15/cup). That is RM450/month!',
      'options': [
        'Stop drinking coffee completely.',
        'Buy a coffee machine (RM200) and brew at home (RM2/cup).',
        'Continue buying it because "it makes me happy".',
      ],
      'correctOptionIndex': 1,
      'feedback':
          'Great compromise! You still get your coffee, but you save ~RM300/month. That is RM3,600 a year!',
    },
    {
      'description':
          'Groceries are getting expensive. You usually spend RM800/month.',
      'options': [
        'Switch to generic/store brands and cook in bulk.',
        'Eat out more often to avoid cooking stress.',
        'Cut out vegetables and fruit to save money.',
      ],
      'correctOptionIndex': 0,
      'feedback':
          'Generic brands often taste the same but cost 30% less. Meal prepping saves both time and money.',
    },
    {
      'description':
          'An investment "guru" promises 20% returns per month if you join his scheme.',
      'options': [
        'Invest RM1,000 just to try it out.',
        'Ignore it. It sounds like a scam.',
        'Borrow money to invest big and get rich quick.',
      ],
      'correctOptionIndex': 1,
      'feedback':
          'If it sounds too good to be true, it is. 20% monthly returns are impossible for legitimate investments.',
    },
    {
      'description':
          'Your electricity bill is high (RM300/month). You run the AC all night.',
      'options': [
        'Use a fan instead of AC on cooler nights.',
        'Stop paying the bill until they send a warning.',
        'Keep using the AC but cut spending on food.',
      ],
      'correctOptionIndex': 0,
      'feedback':
          'Small lifestyle changes like using a fan can cut your bill by half without hurting your health.',
    },
    {
      'description':
          'You have RM10,000 sitting in a normal bank account earning 0.1% interest.',
      'options': [
        'Leave it there; it is safe.',
        'Move it to a High-Yield Savings Account or Fixed Deposit (3-4%).',
        'Withdraw it and keep cash at home.',
      ],
      'correctOptionIndex': 1,
      'feedback':
          'Inflation eats your money. A Fixed Deposit is just as safe but earns you ~RM400/year instead of RM10.',
    },
    {
      'description':
          'Subscription Audit! You pay for Netflix, Spotify, Disney+, and Gym, totaling RM200/month.',
      'options': [
        'Cancel everything immediately.',
        'Keep them all; you use them sometimes.',
        'Cancel the ones you haven\'t used in the last 30 days.',
      ],
      'correctOptionIndex': 2,
      'feedback':
          'You don\'t have to live like a monk. Just cut the "zombie subscriptions" you pay for but don\'t use.',
    },
    {
      'description':
          'You need a new laptop for work. A decent one is RM2,500. A high-end gaming one is RM6,000.',
      'options': [
        'Buy the gaming laptop because it looks cool.',
        'Buy the RM2,500 laptop that meets your work needs.',
        'Buy the cheapest RM1,000 laptop that might be slow.',
      ],
      'correctOptionIndex': 1,
      'feedback':
          'Buy for utility, not vanity. The gaming laptop is a "Want" disguised as a "Need".',
    },
    {
      'description':
          'Your credit card bill is RM2,000. You can pay the "Minimum Amount" of RM100.',
      'options': [
        'Pay only the RM100 minimum.',
        'Pay the full RM2,000 immediately.',
        'Pay RM1,000 now and the rest next month.',
      ],
      'correctOptionIndex': 1,
      'feedback':
          'ALWAYS pay in full. Paying the minimum triggers high interest (15-18%) on the remaining balance.',
    },
    {
      'description':
          'You see a "Buy 1 Free 1" sale for shoes, but you don\'t need shoes.',
      'options': [
        'Buy them! It is a great deal.',
        'Walk away. Spending money on things you don\'t need is wasting, not saving.',
        'Buy them and try to resell them online.',
      ],
      'correctOptionIndex': 1,
      'feedback':
          'A bargain isn\'t a bargain if you didn\'t need it. You saved 100% by not buying anything.',
    },
    {
      'description': 'Your insurance premium increased by RM50/month.',
      'options': [
        'Cancel the insurance to save money.',
        'Review your policy and compare with other providers.',
        'Just pay it without checking.',
      ],
      'correctOptionIndex': 1,
      'feedback':
          'Never cancel insurance—you leave yourself vulnerable. Shopping around ensures you get the best rate.',
    },
    {
      'description': 'You want to start investing but don\'t know how.',
      'options': [
        'Wait until you are rich to start.',
        'Pay an expensive course to learn the "secrets".',
        'Start small (RM100) in a low-risk Robo-advisor or index fund.',
      ],
      'correctOptionIndex': 2,
      'feedback':
          'Time in the market beats timing the market. Start small and learn as you go.',
    },
  ];

  // ✅ FUNCTION TO UPLOAD NEED WANT ITEMS
  Future<void> uploadNeedWantItems() async {
    print("🚀 STARTED UPLOADING...");
    final collection = firestore.collection('game_items');

    for (var item in _needWantItems) {
      // Check if item exists to avoid duplicates (Optional but safer)
      final existing = await collection
          .where('name', isEqualTo: item['name'])
          .get();
      if (existing.docs.isEmpty) {
        await collection.add(item);
        print("✅ Added: ${item['name']}");
      } else {
        print("⚠️ Skipped (Already exists): ${item['name']}");
      }
    }
    print("🎉 FINISHED UPLOADING!");
  }

  // ✅ FUNCTION TO UPLOAD MEMORY ITEMS
  Future<void> uploadMemoryItems() async {
    print("🚀 UPLOADING MEMORY ITEMS...");
    final collection = firestore.collection('memory_items');

    for (var item in _memoryItems) {
      final existing = await collection
          .where('name', isEqualTo: item['name'])
          .get();
      if (existing.docs.isEmpty) {
        await collection.add(item);
        print("✅ Added: ${item['name']}");
      } else {
        print("⚠️ Skipped: ${item['name']}");
      }
    }
    print("🎉 MEMORY ITEMS UPLOADED!");
  }

  // ✅ FUNCTION TO UPLOAD BUDGET SCENARIOS
  Future<void> uploadBudgetScenarios() async {
    print("🚀 UPLOADING BUDGET SCENARIOS...");
    final collection = firestore.collection('budget_scenarios');

    // Optional: Delete old scenarios to prevent duplicates
    var snapshots = await collection.get();
    for (var doc in snapshots.docs) {
      await doc.reference.delete();
    }

    for (var item in _budgetScenarios) {
      await collection.add(item);
      print("✅ Added Scenario: ${item['description'].substring(0, 20)}...");
    }
    print("🎉 BUDGET SCENARIOS UPLOADED!");
  }
}
