//
//  MaterialQuizBank.swift
//  SmartRecycler
//

import Foundation

enum MaterialQuizBank {
    static let levelCount = 10
    static let questionsPerLevel = 5
    static let passThreshold = 0.7
    static func points(forLevel level: Int) -> Int {
        switch level {
        case 1: return 10
        case 2: return 15
        case 3: return 20
        case 4: return 25
        case 5: return 30
        case 6: return 40
        case 7: return 50
        case 8: return 60
        case 9: return 75
        case 10: return 100
        default: return 10
        }
    }

    static func difficultyTitle(for level: Int) -> String {
        switch level {
        case 1: return "Beginner"
        case 2: return "Basic Knowledge"
        case 3: return "Understanding Materials"
        case 4: return "Recycling Practices"
        case 5: return "Intermediate Knowledge"
        case 6: return "Advanced Recycling"
        case 7: return "Expert Understanding"
        case 8: return "Technical Knowledge"
        case 9: return "Professional Knowledge"
        case 10: return "Master Challenge"
        default: return "Quiz"
        }
    }

    static func questions(forLevel level: Int) -> [MaterialQuizQuestion] {
        allQuestions.filter { $0.level == level }
    }

    static let allQuestions: [MaterialQuizQuestion] = rawEntries.map { entry in
        let slot = (entry.number - 1) % 4
        let options = orderedOptions(correct: entry.correct, wrong: entry.wrong, correctSlot: slot)
        return MaterialQuizQuestion(
            id: "q\(entry.number)",
            level: entry.level,
            difficulty: difficultyTitle(for: entry.level),
            prompt: entry.prompt,
            options: options,
            correctIndex: slot,
            materialCategory: entry.category,
            explanation: entry.explanation,
            points: points(forLevel: entry.level)
        )
    }

  // MARK: - Private

    private struct RawEntry {
        let number: Int
        let level: Int
        let category: String
        let prompt: String
        let correct: String
        let wrong: [String]
        let explanation: String
    }

    private static func orderedOptions(correct: String, wrong: [String], correctSlot: Int) -> [String] {
        var distractors = Array(wrong.prefix(3))
        while distractors.count < 3 {
            distractors.append("None of these")
        }
        let slot = min(max(correctSlot, 0), 3)
        var options = ["", "", "", ""]
        var wrongIndex = 0
        for index in 0..<4 {
            if index == slot {
                options[index] = correct
            } else {
                options[index] = distractors[wrongIndex]
                wrongIndex += 1
            }
        }
        return options
    }

    private static let rawEntries: [RawEntry] = [
        RawEntry(number: 1, level: 1, category: "Plastic", prompt: "Which of these is commonly made from plastic?",
                 correct: "Water bottle", wrong: ["Newspaper", "Glass cup", "Wooden chair"],
                 explanation: "Many water bottles are made from PET plastic."),
        RawEntry(number: 2, level: 1, category: "Paper", prompt: "Which bin is commonly used for recyclable paper?",
                 correct: "Paper recycling bin", wrong: ["Food waste bin", "General waste bin", "Glass bin"],
                 explanation: "Clean, dry paper is generally accepted in paper recycling collections."),
        RawEntry(number: 3, level: 1, category: "Metal", prompt: "Which everyday object is commonly made from aluminium?",
                 correct: "Aluminium drink can", wrong: ["Notebook", "Ceramic plate", "Plastic bag"],
                 explanation: "Many drinks cans are made from aluminium."),
        RawEntry(number: 4, level: 1, category: "Glass", prompt: "Which of these is commonly recyclable as glass packaging?",
                 correct: "Glass bottle", wrong: ["Ceramic mug", "Mirror", "Drinking glass"],
                 explanation: "Glass bottles are widely accepted in glass packaging recycling."),
        RawEntry(number: 5, level: 1, category: "General", prompt: "Why should we recycle materials?",
                 correct: "To conserve resources and reduce waste", wrong: ["To increase rubbish", "To waste resources", "To make more pollution"],
                 explanation: "Recycling can reduce demand for virgin raw materials and help conserve resources."),

        RawEntry(number: 6, level: 2, category: "Plastic", prompt: "What does PET stand for?",
                 correct: "Polyethylene Terephthalate", wrong: ["Plastic Energy Technology", "Paper Environmental Type", "Plastic Exchange Technique"],
                 explanation: "PET is a common plastic used in drinks bottles and food packaging."),
        RawEntry(number: 7, level: 2, category: "Paper", prompt: "Which paper item is usually unsuitable for ordinary paper recycling?",
                 correct: "Greasy pizza box section", wrong: ["Newspaper", "Office paper", "Clean cardboard"],
                 explanation: "Food contamination can affect paper recycling. Clean sections may still be recyclable."),
        RawEntry(number: 8, level: 2, category: "Metal", prompt: "What is a common material used to make food cans?",
                 correct: "Steel", wrong: ["Cotton", "Wood", "Rubber"],
                 explanation: "Many food cans are made from steel."),
        RawEntry(number: 9, level: 2, category: "Glass", prompt: "What is the main raw material used to manufacture ordinary glass?",
                 correct: "Sand (silica)", wrong: ["Plastic", "Cotton", "Wood"],
                 explanation: "Silica sand is a major ingredient in common glass production."),
        RawEntry(number: 10, level: 2, category: "General", prompt: "What should you generally do before recycling an empty food container?",
                  correct: "Remove significant food residue", wrong: ["Fill it with water", "Break it into pieces", "Burn it"],
                  explanation: "Follow local instructions and empty containers, removing excess food residue where required."),

        RawEntry(number: 11, level: 3, category: "Plastic", prompt: "What does the recycling symbol with number 1 usually represent?",
                 correct: "PET", wrong: ["PVC", "Polystyrene", "HDPE"],
                 explanation: "Resin identification code 1 represents polyethylene terephthalate."),
        RawEntry(number: 12, level: 3, category: "Paper", prompt: "What is cardboard primarily made from?",
                 correct: "Wood-based cellulose fibres", wrong: ["Metal fibres", "Glass particles", "Plastic fibres only"],
                 explanation: "Paper and cardboard are mainly made from cellulose fibres, usually obtained from wood."),
        RawEntry(number: 13, level: 3, category: "Metal", prompt: "Which property makes aluminium useful for recycling?",
                 correct: "It can be melted and remade", wrong: ["It cannot melt", "It dissolves in water", "It becomes paper"],
                 explanation: "Aluminium can be remelted and formed into new products."),
        RawEntry(number: 14, level: 3, category: "Glass", prompt: "Why is ceramic generally unsuitable for glass bottle recycling?",
                 correct: "It has different melting properties", wrong: ["It is too colourful", "It is made from paper", "It floats in water"],
                 explanation: "Ceramic can interfere with the glass recycling process."),
        RawEntry(number: 15, level: 3, category: "Plastic", prompt: "Which plastic is commonly used in milk bottles in the UK?",
                 correct: "HDPE", wrong: ["Glass", "Paper", "Copper"],
                 explanation: "High-density polyethylene is commonly used for plastic milk bottles."),

        RawEntry(number: 16, level: 4, category: "Plastic", prompt: "What should you usually do with an empty plastic drinks bottle before recycling?",
                 correct: "Empty it and follow local preparation instructions", wrong: ["Fill it with sand", "Burn it", "Mix it with food waste"],
                 explanation: "Empty bottles are easier to process. Follow your local council's instructions about caps and labels."),
        RawEntry(number: 17, level: 4, category: "Paper", prompt: "Why should paper generally be kept dry before recycling?",
                 correct: "Moisture can damage paper fibres and reduce quality", wrong: ["Wet paper becomes metal", "Water makes paper magnetic", "Wet paper becomes glass"],
                 explanation: "Excess moisture can contaminate paper recycling and damage the fibres."),
        RawEntry(number: 18, level: 4, category: "Metal", prompt: "What should you do with an empty aluminium drink can?",
                 correct: "Put it in an appropriate metal recycling collection", wrong: ["Put it in a glass recycling bin", "Burn it", "Bury it"],
                 explanation: "Aluminium drinks cans are commonly accepted in metal recycling collections."),
        RawEntry(number: 19, level: 4, category: "Glass", prompt: "Why should broken glass be handled carefully?",
                 correct: "It can produce sharp edges", wrong: ["It turns into plastic", "It becomes magnetic", "It produces paper"],
                 explanation: "Broken glass can cause cuts and injuries. Follow local broken-glass disposal instructions."),
        RawEntry(number: 20, level: 4, category: "General", prompt: "What is contamination in recycling?",
                 correct: "Adding unsuitable materials to recyclable waste", wrong: ["Cleaning recyclable objects", "Reusing an object", "Sorting materials correctly"],
                 explanation: "Contamination happens when unsuitable materials or substances enter a recycling stream."),

        RawEntry(number: 21, level: 5, category: "Plastic", prompt: "Which of these plastics is commonly used in detergent bottles?",
                 correct: "HDPE", wrong: ["Paper", "Glass", "Aluminium"],
                 explanation: "HDPE is widely used in household cleaning product containers."),
        RawEntry(number: 22, level: 5, category: "Paper", prompt: "What is the main purpose of pulping in paper recycling?",
                 correct: "Separating paper into fibres", wrong: ["Turning paper into metal", "Producing plastic", "Melting paper"],
                 explanation: "Pulping separates paper into fibres so they can be used to make new paper products."),
        RawEntry(number: 23, level: 5, category: "Metal", prompt: "Why are steel cans attracted to magnets?",
                 correct: "Steel contains iron", wrong: ["Steel contains paper", "Steel is made from plastic", "Steel is made from glass"],
                 explanation: "Iron-containing steel is magnetic, making magnetic separation useful in recycling facilities."),
        RawEntry(number: 24, level: 5, category: "Glass", prompt: "What happens to glass during recycling?",
                 correct: "It is melted and formed into new products", wrong: ["It becomes paper", "It dissolves completely", "It turns into wood"],
                 explanation: "Recovered glass is processed and melted to manufacture new glass products."),
        RawEntry(number: 25, level: 5, category: "Plastic", prompt: "Which of these is a thermoplastic?",
                 correct: "PET", wrong: ["Ceramic", "Wood", "Concrete"],
                 explanation: "PET is a thermoplastic, meaning it can soften when heated and be reshaped."),

        RawEntry(number: 26, level: 6, category: "Plastic", prompt: "What is mechanical plastic recycling?",
                 correct: "Physically processing plastic into reusable material", wrong: ["Burning all plastic", "Turning plastic directly into paper", "Mixing plastic with food"],
                 explanation: "Mechanical recycling typically involves sorting, cleaning, shredding and remelting plastic."),
        RawEntry(number: 27, level: 6, category: "Paper", prompt: "What does de-inking mean in paper recycling?",
                 correct: "Removing printing inks from recovered paper fibres", wrong: ["Adding more ink", "Turning paper into metal", "Melting paper"],
                 explanation: "De-inking removes printing ink to improve the quality of recovered paper pulp."),
        RawEntry(number: 28, level: 6, category: "Metal", prompt: "What is the difference between ferrous and non-ferrous metals?",
                 correct: "Ferrous metals contain iron; non-ferrous metals do not", wrong: ["Ferrous metals are always plastic", "Non-ferrous metals are always magnetic", "There is no difference"],
                 explanation: "Steel and iron are ferrous metals, while aluminium and copper are non-ferrous."),
        RawEntry(number: 29, level: 6, category: "Glass", prompt: "What is cullet?",
                 correct: "Crushed recycled glass used in glass manufacturing", wrong: ["A type of plastic", "A paper recycling machine", "A metal alloy"],
                 explanation: "Cullet is recycled glass that can be melted to produce new glass."),
        RawEntry(number: 30, level: 6, category: "General", prompt: "What does the circular economy aim to achieve?",
                 correct: "Keep resources in use for as long as possible", wrong: ["Increase unnecessary waste", "Stop repairing products", "Use materials only once"],
                 explanation: "The circular economy focuses on reducing waste, extending product life and keeping materials circulating."),

        RawEntry(number: 31, level: 7, category: "Plastic", prompt: "Why can mixed plastic materials be difficult to recycle together?",
                 correct: "Different polymers may have incompatible processing properties", wrong: ["All plastics melt at exactly the same temperature", "Plastic cannot be sorted", "Plastic always dissolves in water"],
                 explanation: "Different polymer types have different chemical and physical properties, which can affect recycled material quality."),
        RawEntry(number: 32, level: 7, category: "Paper", prompt: "What is a major limitation of repeatedly recycling paper fibres?",
                 correct: "Fibres become shorter and weaker", wrong: ["Fibres become metal", "Paper becomes glass", "Fibres become magnetic"],
                 explanation: "Repeated processing can shorten and weaken cellulose fibres."),
        RawEntry(number: 33, level: 7, category: "Metal", prompt: "Why is aluminium recycling generally less energy-intensive than producing primary aluminium?",
                 correct: "Recycling avoids much of the energy-intensive extraction and refining process", wrong: ["Aluminium needs no processing", "Aluminium turns into paper", "Recycling always uses zero energy"],
                 explanation: "Producing primary aluminium from bauxite requires substantial electricity, while remelting scrap aluminium uses much less energy."),
        RawEntry(number: 34, level: 7, category: "Glass", prompt: "Why is colour sorting important in some glass recycling systems?",
                 correct: "Different glass colours can affect the quality and colour of new products", wrong: ["Glass colours determine its weight only", "Colour changes glass into metal", "All glass must be painted"],
                 explanation: "Colour separation helps manufacturers produce glass with the required appearance and specifications."),
        RawEntry(number: 35, level: 7, category: "General", prompt: "What is downcycling?",
                 correct: "Recycling material into a product of lower quality or functionality", wrong: ["Reusing an object without changing it", "Repairing an object", "Producing new raw material from mining"],
                 explanation: "Downcycling reduces material quality or functionality compared with its original application."),

        RawEntry(number: 36, level: 8, category: "Plastic", prompt: "Which polymer is commonly associated with recycling code number 5?",
                 correct: "PP (Polypropylene)", wrong: ["PET", "PVC", "HDPE"],
                 explanation: "Code 5 identifies polypropylene, often used in food containers and bottle caps."),
        RawEntry(number: 37, level: 8, category: "Paper", prompt: "What is the purpose of screening during paper recycling?",
                 correct: "Removing unwanted particles and contaminants", wrong: ["Increasing paper moisture", "Adding plastic to paper", "Melting cellulose fibres"],
                 explanation: "Screening separates unwanted materials from the pulp."),
        RawEntry(number: 38, level: 8, category: "Metal", prompt: "What is eddy-current separation used for?",
                 correct: "Separating non-ferrous metals such as aluminium", wrong: ["Separating paper from water", "Melting glass", "Sorting plastic by colour only"],
                 explanation: "Eddy currents create forces that help separate conductive non-ferrous metals from other materials."),
        RawEntry(number: 39, level: 8, category: "Glass", prompt: "What is the main advantage of using recycled glass in manufacturing?",
                 correct: "It can reduce the need for virgin raw materials and energy", wrong: ["It always increases product weight", "It prevents glass from melting", "It turns glass into plastic"],
                 explanation: "Using cullet can reduce raw material consumption and melting energy requirements."),
        RawEntry(number: 40, level: 8, category: "General", prompt: "What is life cycle assessment (LCA)?",
                 correct: "Assessing environmental impacts across a product's life cycle", wrong: ["Measuring only an object's weight", "Counting how many times an object is used", "Measuring only the colour of packaging"],
                 explanation: "LCA examines impacts from raw material extraction through production, use and end-of-life."),

        RawEntry(number: 41, level: 9, category: "Plastic", prompt: "What is chemical recycling?",
                 correct: "Processing plastic into chemical feedstocks or other chemical products", wrong: ["Washing plastic with water only", "Sorting plastic by colour", "Compressing plastic into blocks only"],
                 explanation: "Chemical recycling uses processes such as depolymerisation or pyrolysis, depending on the polymer and technology."),
        RawEntry(number: 42, level: 9, category: "Paper", prompt: "What does the term recycled fibre yield refer to?",
                 correct: "The amount of usable fibre recovered from processed waste paper", wrong: ["The weight of a paper bin", "The colour of newspaper", "The number of trees in a forest"],
                 explanation: "Fibre yield measures the usable material recovered during recycling."),
        RawEntry(number: 43, level: 9, category: "Metal", prompt: "What is dross in aluminium recycling?",
                 correct: "A by-product containing oxides and other materials formed during melting", wrong: ["Pure recycled paper", "A type of glass", "A plastic coating"],
                 explanation: "Dross forms on or near the surface of molten aluminium and can contain recoverable metal."),
        RawEntry(number: 44, level: 9, category: "Glass", prompt: "What is thermal shock in glass?",
                 correct: "Stress caused by rapid temperature changes", wrong: ["Glass changing into paper", "Glass becoming magnetic", "Glass dissolving in water"],
                 explanation: "Uneven temperature changes can create stresses that cause glass to crack or break."),
        RawEntry(number: 45, level: 9, category: "General", prompt: "What does extended producer responsibility (EPR) mean?",
                 correct: "Producers take greater responsibility for the environmental impacts of their products and packaging", wrong: ["Consumers must manufacture their own products", "Recycling facilities stop operating", "Producers are exempt from waste responsibilities"],
                 explanation: "EPR policies make producers responsible for certain costs and obligations associated with products and packaging at end of life."),

        RawEntry(number: 46, level: 10, category: "Plastic", prompt: "Why can multilayer plastic packaging be particularly challenging to recycle?",
                 correct: "Different bonded layers can be difficult to separate economically", wrong: ["It contains only one polymer", "It always dissolves in water", "It cannot be identified"],
                 explanation: "Multilayer packaging often combines materials with different properties, complicating separation and recycling."),
        RawEntry(number: 47, level: 10, category: "Paper", prompt: "Why can recycled paper production require additional virgin fibres?",
                 correct: "Recovered fibres gradually lose strength and quality", wrong: ["Recycled paper cannot contain cellulose", "Virgin fibres are magnetic", "Recycled paper always contains plastic"],
                 explanation: "Fibre degradation means fresh fibres are sometimes needed to maintain paper product quality."),
        RawEntry(number: 48, level: 10, category: "Metal", prompt: "What is a major challenge when recycling mixed metal waste?",
                 correct: "Efficiently separating different metal types and alloys", wrong: ["Metals cannot be melted", "Metals are always transparent", "All metals have identical properties"],
                 explanation: "Different metals and alloys have different compositions and processing requirements, so effective sorting is essential."),
        RawEntry(number: 49, level: 10, category: "Glass", prompt: "Why can heat-resistant borosilicate glass be problematic in ordinary container glass recycling?",
                 correct: "It has a different thermal expansion and melting behaviour", wrong: ["It is always made of plastic", "It cannot withstand heat", "It is a type of paper"],
                 explanation: "Borosilicate glass has different thermal properties from common soda-lime container glass and can cause quality problems if mixed into the wrong recycling stream."),
        RawEntry(number: 50, level: 10, category: "General", prompt: "Which approach is generally the most resource-efficient for a functional product that can safely continue to be used?",
                 correct: "Reuse it", wrong: ["Immediately destroy it", "Send it to landfill", "Replace it with a new product"],
                 explanation: "Reuse can preserve the product's existing materials and the energy invested in manufacturing it, avoiding the need for immediate replacement."),
    ]
}