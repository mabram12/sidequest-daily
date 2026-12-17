import Foundation

enum QuestCatalog {
    static let packs: [QuestPack] = [
        QuestPack(id: "starter", name: "Starter Trail", tagline: "Everyday quests to get you moving.", icon: "figure.walk", productID: nil),
        QuestPack(id: "urban", name: "Urban Explorer", tagline: "Hidden corners of your own town.", icon: "building.2", productID: "com.mabram12.sidequest.pack.urban"),
        QuestPack(id: "nightowl", name: "Night Owl", tagline: "Quests that only work after dark.", icon: "moon.stars", productID: "com.mabram12.sidequest.pack.nightowl"),
        QuestPack(id: "courage", name: "Social Courage", tagline: "Small brave moments with real people.", icon: "hands.sparkles", productID: "com.mabram12.sidequest.pack.courage"),
        QuestPack(id: "polyglot", name: "Polyglot & Brain", tagline: "Bite-sized learning, out in the world.", icon: "character.book.closed", productID: "com.mabram12.sidequest.pack.polyglot"),
    ]

    static let bundleProductID = "com.mabram12.sidequest.allpacks"

    static func pack(_ id: String) -> QuestPack? { packs.first { $0.id == id } }

    private static func q(_ id: String, _ title: String, _ detail: String, _ vibe: Vibe, _ d: Difficulty, _ slots: [TimeSlot] = [], pack: String) -> Quest {
        Quest(id: id, title: title, detail: detail, vibe: vibe, difficulty: d, slots: slots, packID: pack)
    }

    static let all: [Quest] = starter + urban + nightowl + courage + polyglot

    static let starter: [Quest] = [
        q("s01", "Walk a street you've never walked", "Pick a street within 15 minutes of you that you have never set foot on. Walk its full length.", .explore, .easy, pack: "starter"),
        q("s02", "Find the oldest thing nearby", "Find a building, tree, sign or plaque that looks older than everything around it. Photograph it.", .explore, .medium, pack: "starter"),
        q("s03", "Follow the third left", "Leave your door and take the third left turn you find, then the third right. See where you end up.", .explore, .medium, [.morning, .afternoon], pack: "starter"),
        q("s04", "Sunrise or sunset, on purpose", "Stop whatever you're doing and watch the sky change for five full minutes.", .chill, .easy, [.morning, .evening], pack: "starter"),
        q("s05", "Ten-minute sketch", "Draw whatever is in front of you for ten minutes. Bad drawings count.", .create, .easy, pack: "starter"),
        q("s06", "Learn one phrase in a new language", "Pick a language you don't speak and learn how to say 'Have a nice day'. Say it out loud to someone (or a mirror).", .learn, .easy, pack: "starter"),
        q("s07", "Compliment a stranger", "Give one genuine, specific compliment to someone you don't know.", .connect, .medium, [.morning, .afternoon, .evening], pack: "starter"),
        q("s08", "Message someone you miss", "Send a message to a person you haven't spoken to in over six months.", .connect, .easy, pack: "starter"),
        q("s09", "Eat something you've never tried", "Order, buy or cook a food you have genuinely never eaten before.", .bold, .medium, [.afternoon, .evening], pack: "starter"),
        q("s10", "Phone-free half hour", "Put your phone in another room for 30 minutes. Notice what you do instead.", .chill, .medium, pack: "starter"),
        q("s11", "Find five colours", "Find and photograph something red, orange, yellow, green and blue outside, then pick your favourite.", .create, .easy, [.morning, .afternoon], pack: "starter"),
        q("s12", "Sit somewhere new", "Find a bench, step or wall you've never sat on and spend ten minutes there just watching.", .chill, .easy, pack: "starter"),
        q("s13", "Ask a local for a recommendation", "Ask someone who works nearby for their favourite spot in the area. Go there.", .connect, .hard, [.morning, .afternoon], pack: "starter"),
        q("s14", "Learn a constellation", "Look up one constellation, then try to find it in the real sky tonight.", .learn, .medium, [.evening, .night], pack: "starter"),
        q("s15", "Write a six-word story", "Write a story about today in exactly six words. Put it somewhere you'll see it.", .create, .easy, pack: "starter"),
        q("s16", "Cold-shower finish", "End your shower with 30 seconds of cold water.", .bold, .medium, [.morning], pack: "starter"),
        q("s17", "Identify a tree", "Find a tree near you and work out what species it is.", .learn, .easy, [.morning, .afternoon], pack: "starter"),
        q("s18", "Go up", "Find the highest point you can legally reach nearby: a hill, car park roof or top floor. Take in the view.", .explore, .hard, [.morning, .afternoon, .evening], pack: "starter"),
        q("s19", "Leave a kind note", "Write a short encouraging note and leave it somewhere a stranger will find it.", .connect, .easy, pack: "starter"),
        q("s20", "Take the long way", "Wherever you're going today, take a route you have never used before.", .explore, .easy, pack: "starter"),
        q("s21", "Make a one-minute film", "Shoot a 60-second video of your neighbourhood with no talking. Just sounds.", .create, .medium, [.morning, .afternoon, .evening], pack: "starter"),
        q("s22", "Do one thing slowly", "Make a drink or a meal at half your usual speed, paying attention to every step.", .chill, .easy, pack: "starter"),
        q("s23", "Try a free class or tutorial", "Find a free beginner lesson in anything (juggling, origami, code) and finish it.", .learn, .medium, pack: "starter"),
        q("s24", "Say yes to the next invite", "The next reasonable invitation you get today, say yes.", .bold, .hard, pack: "starter"),
        q("s25", "Spot a hidden detail", "Find something on a building you've passed 100 times but never noticed: a carving, a date, a strange window.", .explore, .medium, [.morning, .afternoon], pack: "starter"),
        q("s26", "Night walk", "Take a 15-minute walk after dark somewhere safe and well lit. Notice how it sounds different.", .chill, .medium, [.evening, .night], pack: "starter"),
        q("s27", "Write tomorrow's headline", "Before bed, write the headline you want tomorrow to have. Read it when you wake up.", .create, .easy, [.evening, .night], pack: "starter"),
        q("s28", "Play a stranger's song", "Ask a friend or stranger for their favourite song and listen to it start to finish.", .connect, .easy, pack: "starter"),
    ]

    static let urban: [Quest] = [
        q("u01", "Ride to the end of the line", "Take any bus or train line to its final stop and explore for 20 minutes.", .explore, .hard, [.morning, .afternoon], pack: "urban"),
        q("u02", "Find a ghost sign", "Hunt down a faded painted advert on an old wall.", .explore, .medium, [.morning, .afternoon], pack: "urban"),
        q("u03", "Map a micro-neighbourhood", "Walk every street inside a single block-sized area and sketch a map from memory.", .create, .hard, [.morning, .afternoon], pack: "urban"),
        q("u04", "Find the smallest shop", "Locate the tiniest independent shop you can and buy something under 5.", .explore, .medium, [.morning, .afternoon], pack: "urban"),
        q("u05", "Door safari", "Photograph five doors that each tell a different story.", .create, .easy, [.morning, .afternoon, .evening], pack: "urban"),
        q("u06", "Read a plaque", "Find a historical plaque or memorial and learn the full story behind it.", .learn, .easy, pack: "urban"),
        q("u07", "Rooftop hunt", "Spot a rooftop garden, terrace or water tower from street level.", .explore, .medium, [.morning, .afternoon], pack: "urban"),
        q("u08", "Market wander", "Visit a market you've never been to and talk to one stallholder.", .connect, .medium, [.morning, .afternoon], pack: "urban"),
        q("u09", "Underground", "Find a tunnel, underpass or subway with interesting art or architecture.", .explore, .medium, pack: "urban"),
        q("u10", "Street-name origin", "Pick the street you're on and find out who or what it is named after.", .learn, .easy, pack: "urban"),
        q("u11", "Find a public piano", "Track down a public piano, fountain or sculpture you've never seen.", .explore, .hard, [.morning, .afternoon], pack: "urban"),
        q("u12", "Library deep-dive", "Go to a library, pick the 7th book on a random shelf and read a page.", .learn, .easy, [.morning, .afternoon], pack: "urban"),
    ]

    static let nightowl: [Quest] = [
        q("n01", "Count the stars", "Find the darkest spot you safely can and count every star you can see.", .chill, .easy, [.night, .evening], pack: "nightowl"),
        q("n02", "Neon hunt", "Photograph three neon or illuminated signs.", .create, .medium, [.night, .evening], pack: "nightowl"),
        q("n03", "Moon report", "Find the moon, note its phase, and sketch it.", .learn, .easy, [.night, .evening], pack: "nightowl"),
        q("n04", "Late-night snack quest", "Find a place open late you've never eaten from.", .explore, .medium, [.night, .evening], pack: "nightowl"),
        q("n05", "Night sounds list", "Stand outside for five minutes and list every sound you can hear.", .chill, .easy, [.night], pack: "nightowl"),
        q("n06", "Long exposure", "Take a long-exposure or Night Mode photo of moving lights.", .create, .medium, [.night, .evening], pack: "nightowl"),
        q("n07", "Candle hour", "Spend one hour with only candlelight or a single lamp. No screens.", .chill, .medium, [.night, .evening], pack: "nightowl"),
        q("n08", "Midnight letter", "Hand-write a letter to yourself to open in one year.", .create, .easy, [.night], pack: "nightowl"),
        q("n09", "Spot a satellite", "Look up when the ISS or a bright satellite passes and watch it cross.", .learn, .hard, [.night, .evening], pack: "nightowl"),
        q("n10", "Night-time silhouette", "Photograph a silhouette against a lit window or sky.", .create, .easy, [.night, .evening], pack: "nightowl"),
    ]

    static let courage: [Quest] = [
        q("c01", "Learn a stranger's name", "Have a real conversation with someone new and remember their name.", .connect, .medium, [.morning, .afternoon, .evening], pack: "courage"),
        q("c02", "Ask for a tiny discount", "Politely ask for a small discount somewhere it isn't expected. The answer doesn't matter.", .bold, .hard, [.morning, .afternoon], pack: "courage"),
        q("c03", "Eat alone, phone away", "Have a meal or coffee alone in public without your phone.", .bold, .medium, [.morning, .afternoon, .evening], pack: "courage"),
        q("c04", "Thank someone properly", "Tell someone exactly how they helped you and why it mattered.", .connect, .easy, pack: "courage"),
        q("c05", "Join a group thing", "Go to a meetup, class, run club or open mic you've never tried.", .bold, .hard, [.evening, .afternoon], pack: "courage"),
        q("c06", "Ask a 'weird' question", "Ask a friend a question you've always wondered but never asked.", .connect, .easy, pack: "courage"),
        q("c07", "Sing in public", "Sing (or hum loudly) for ten seconds where someone can hear you.", .bold, .medium, [.morning, .afternoon, .evening], pack: "courage"),
        q("c08", "Offer help", "Offer a hand to someone who looks like they need it.", .connect, .medium, [.morning, .afternoon, .evening], pack: "courage"),
        q("c09", "Share something you made", "Show someone a thing you made, even if you think it's not good.", .bold, .easy, pack: "courage"),
        q("c10", "Call, don't text", "Phone someone you'd usually text.", .connect, .easy, [.morning, .afternoon, .evening], pack: "courage"),
    ]

    static let polyglot: [Quest] = [
        q("p01", "Order in another language", "Learn how to order a drink in a new language and use it (or practise it with a friend).", .learn, .hard, [.morning, .afternoon, .evening], pack: "polyglot"),
        q("p02", "Count to ten", "Learn to count to ten in a language with a different alphabet.", .learn, .easy, pack: "polyglot"),
        q("p03", "Label your kitchen", "Stick notes on five kitchen items with their names in a new language.", .learn, .easy, pack: "polyglot"),
        q("p04", "Learn a knot", "Learn and tie a bowline (or any knot you don't know) from memory.", .learn, .medium, pack: "polyglot"),
        q("p05", "Translate a sign", "Find a sign in another language nearby and work out what it says.", .learn, .medium, [.morning, .afternoon], pack: "polyglot"),
        q("p06", "Memorise a short poem", "Learn four lines of a poem by heart and recite it to someone.", .learn, .medium, pack: "polyglot"),
        q("p07", "Teach someone something", "Teach a friend one thing you know in under five minutes.", .connect, .easy, pack: "polyglot"),
        q("p08", "Learn a card trick", "Learn one simple card or coin trick and perform it.", .create, .medium, pack: "polyglot"),
        q("p09", "Bird by ear", "Identify one bird by its song using a field guide or app.", .learn, .hard, [.morning], pack: "polyglot"),
        q("p10", "Five new words", "Find five words in your own language you didn't know, and use one today.", .learn, .easy, pack: "polyglot"),
    ]
}
