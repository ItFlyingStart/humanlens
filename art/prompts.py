"""Everything the art is generated from. Same scene, same seed: the people and
the place stay the same, and only the described action changes."""

STYLE = (
    "Cinematic painterly 3D game illustration, semi-realistic stylised adult "
    "characters with natural, understated expressions, soft warm golden light, "
    "shallow depth of field, rich detail, deep navy shadows and warm amber "
    "highlights, premium story-game key art. No text, no logos. "
)

# Without characters; naming them would put people in the picture.
PLACE_STYLE = (
    "Cinematic painterly 3D game environment, soft warm golden light, rich "
    "detail, deep navy shadows and warm amber highlights, premium story-game "
    "key art, deserted and completely empty. No text, no logos. "
)

SCENE_SIZE = (1024, 1280)
PORTRAIT_SIZE = (1024, 1824)
SQUARE_SIZE = (1024, 1024)

# Scene: seed, the unchanging setting, and one action per story moment.
SCENES = {
    "case_001": (71, (
        "A cosy detailed European cafe at golden hour, wooden table with two "
        "coffee cups and a small vase of white flowers, blurred guests and warm "
        "pendant lamps behind. On the left sits a man in his early thirties with "
        "short dark brown wavy hair, light stubble and a denim-blue button "
        "shirt. On the right sits a woman around thirty with long dark curly "
        "hair and a red knitted sweater. Medium shot from across the table, both "
        "visible from the waist up. "
    ), [
        "The two are talking: she speaks with a small hand gesture, he looks at "
        "her and listens. No phone visible.",
        "The man looks down at a smartphone he holds in his hand above the "
        "table. The woman looks at him.",
        "The woman leans in slightly and asks a question with raised eyebrows. "
        "The man looks at her and answers briefly, his mouth slightly open, both "
        "hands around his cup. No phone visible.",
        "The man has turned his head completely away from the woman, his face in "
        "profile pointing to the left edge of the picture, looking at the "
        "glass entrance door of the cafe at the far left. The woman looks at "
        "him. No phone visible.",
        "The man looks down again at the smartphone he holds low in both hands "
        "in front of his chest. The woman holds her cup and looks at him.",
    ]),
    "case_002": (112, (
        "A bright modern office meeting room with plants, large windows and a "
        "city view in late afternoon light, a wooden table with notebooks and "
        "paper plans. Exactly three colleagues sit side by side behind the table "
        "facing the viewer. Left: a woman in her fifties with short silver hair "
        "and a mustard blazer. Middle: a young man with glasses, short black "
        "hair and a dark green sweater. Right: a tall man in his forties with "
        "dark skin, a shaved head, a short beard and a light blue shirt. Medium "
        "shot, all three visible from the waist up. "
    ), [
        "The woman on the left points at a plan on the table and explains it. "
        "The two men look at the plan.",
        "The man in the middle speaks, mouth slightly open, one hand slightly "
        "raised. The other two look at him.",
        "The man on the right talks with an open hand gesture. The man in the "
        "middle has turned his head to the right and looks at him, mouth closed. "
        "The woman on the left looks at the man on the right.",
        "The woman on the left and the man on the right talk to each other "
        "across the table. The man in the middle sits quietly between them with "
        "his mouth closed and folded hands, looking down at the plan.",
    ]),
    "case_003": (203, (
        "A detailed city park on a sunny late afternoon, a curved gravel path, "
        "old trees, flower beds, a pond and a bench in the background. Exactly "
        "two people stand facing each other on the path. On the left a man in "
        "his fifties with grey curly hair, round glasses and an olive green "
        "jacket. On the right a woman in her forties with straight blond hair in "
        "a ponytail and a coral red coat. Full-length view, both completely "
        "visible from head to feet, camera at a distance. "
    ), [
        "There is a wide empty stretch of path between them: the man stands "
        "near the left edge of the picture, the woman near the right edge. They "
        "greet each other from this distance with a small wave.",
        "The woman stands extremely close to the man, face to face, their coats "
        "almost touching, no space between them. She talks with a hand gesture. "
        "Both stand in the left half of the picture; the path on the right half "
        "is empty.",
        "The man takes a big step backwards, in a wide stride with his rear "
        "foot far behind him toward the left edge of the picture and his body "
        "leaning away, arms down at his sides, his face still toward the "
        "woman. A clear gap of path has opened between them. The woman stands "
        "still with one hand open and talks.",
        "The man stands near the left edge and the woman near the right edge, "
        "with a wide gap of empty path between them. They talk calmly, both "
        "standing upright with relaxed arms.",
    ]),
    "case_004": (318, (
        "A warm open-plan office with brick walls, shelves, plants and desk "
        "lamps in evening light. Exactly two colleagues sit at one large desk. "
        "On the left a woman in her thirties with dark skin, short natural hair "
        "and a white blouse. On the right a man in his late twenties of East "
        "Asian descent with chin-length black hair and a burgundy cardigan, an "
        "open laptop on the desk in front of him seen from the side. Medium "
        "shot, both visible from the waist up. "
    ), [
        "The woman on the left holds out a paper folder and asks him something. "
        "The man looks at her.",
        "The man looks thoughtfully ahead with his mouth closed and does not "
        "speak, his hands resting on the desk. The woman looks at him and "
        "waits, the folder on the desk.",
        "The man has turned his head down and looks at the screen of his "
        "laptop, one hand on it. The woman looks at him.",
        "The man looks at the woman and speaks, one hand slightly raised in a "
        "calm gesture. The woman listens.",
    ]),
    "case_005": (427, (
        "A busy charming cafe terrace room with green plants, tiled floor and "
        "colourful lamps at midday, a round marble table with two glasses of "
        "water. On the left sits a woman in her twenties with straight "
        "shoulder-length black hair and a yellow cardigan. On the right sits a "
        "man in his twenties with red-brown hair, freckles and a navy striped "
        "sweater. Medium shot from across the table, both visible from the "
        "waist up. "
    ), [
        "The man tells a story with both hands in the air. The woman looks at "
        "him. A closed menu lies on the table.",
        "The woman holds an open cafe menu in both hands and reads it, eyes "
        "down. The man talks and looks at her.",
        "The woman turns a page of the open menu with one hand, eyes down on "
        "the menu. The man continues his story with one raised hand.",
        "The woman keeps her eyes down on the open menu and says a short word, "
        "lips slightly parted. The man leans forward and talks.",
    ]),
    "case_006": (533, (
        "A wide park avenue with old trees in autumn colours, warm low sunlight "
        "and long shadows. Exactly four adult friends walk toward the viewer. "
        "Three walk side by side in front, in the middle and on the right: a "
        "woman with a teal coat, a man with a brown leather jacket and a woman "
        "with a white hat. The fourth, a person with short dark hair, a plum "
        "purple coat and a grey scarf, walks alone far behind them on the left "
        "side of the path, ten metres further away and therefore clearly "
        "smaller in the picture. Full-length view. "
    ), [
        "The three friends in front chat with each other. The person behind "
        "walks calmly.",
        "The three friends in front look at each other and laugh. A long "
        "empty stretch of path lies between them and the small distant person "
        "behind.",
        "The person behind on the left has raised their head and looks up at the "
        "trees at the side of the path. The three in front chat.",
        "The woman with the teal coat has stopped and turned around, seen from "
        "behind, one hand beside her mouth, calling out to the distant person "
        "on the left, who looks at her.",
    ]),
}

HEROINE = (
    "a woman around thirty with short curly auburn-brown hair, a beige trench "
    "coat and a burgundy scarf"
)

# Name: size, seed, prompt.
PORTRAITS = {
    "hero_home": (PORTRAIT_SIZE, 5, (
        f"Portrait of the game's heroine: {HEROINE}, looking up and to the "
        "side, calm and curious, mouth closed with a slight smile, relaxed "
        "eyes, in front of a fictional elegant European old city with domes and "
        "lamplit streets at dusk, pink flowers at the left edge. Waist up in "
        "the lower two thirds of the picture, wide calm blue evening sky above "
        "her head."
    )),
    "hero_debrief": (SCENE_SIZE, 5, (
        f"Portrait of the game's heroine: {HEROINE}, looking at the viewer with "
        "a warm, friendly closed-mouth smile, in a sunlit garden with pink "
        "flowers and soft golden light. Head and shoulders."
    )),
    "hero_avatar": (SQUARE_SIZE, 5, (
        f"Close-up portrait of the game's heroine: {HEROINE}, looking slightly "
        "to the side with a slight smile, face centred. She is alone in front "
        "of a plain smooth golden background without any other people."
    )),
    "city_map": (PORTRAIT_SIZE, 640, (
        "High aerial view of a fictional enchanting European river city at "
        "dusk, seen diagonally from above, thousands of small warm lights in "
        "the windows, deep blue shadows, winding river with stone bridges. In "
        "the upper left a lively square with cafe terraces and parasols. In the "
        "middle right an elegant office district with taller glass and stone "
        "buildings. In the lower left a large green park with trees and a pond. "
        "No people, no labels."
    )),
}

PLACES = {
    "place_cafe": (SCENE_SIZE, 71, (
        "A cosy detailed European cafe interior at golden hour, wooden "
        "tables, counter, pendant lamps, flowers, large window with a street "
        "view."
    )),
    "place_office": (SCENE_SIZE, 112, (
        "A warm modern office with plants, large windows with a city view, "
        "wooden desks, lamps and shelves in late afternoon light."
    )),
    "place_park": (SCENE_SIZE, 203, (
        "A detailed city park on a sunny late afternoon, curved gravel "
        "path, old trees, flower beds, pond with a small bridge, bench. No "
        "people."
    )),
}

_MEDAL = (
    "A single collectible game achievement medal, perfectly round, seen "
    "straight from the front, polished engraved gold rim, deep {colour} enamel "
    "centre, glossy premium 3D render, soft studio light, centred on a plain "
    "light grey background, no ribbon, no text. Raised gold emblem in the "
    "centre: {emblem}."
)

MEDALS = {
    name: (SQUARE_SIZE, 900, _MEDAL.format(colour=colour, emblem=emblem))
    for name, (colour, emblem) in {
        "medal_first_case": ("navy blue", "an open book with a small star"),
        "medal_cafe": ("amber brown", "a steaming coffee cup"),
        "medal_office": ("steel blue", "a briefcase"),
        "medal_park": ("forest green", "a tree"),
        "medal_observation": ("teal", "an open eye"),
        "medal_uncertainty": ("violet", "a compass rose"),
        "medal_context": ("royal blue", "a magnifying glass"),
        "medal_response": ("ruby red", "a heart"),
        "medal_all_cases": ("black", "a crown above a laurel wreath"),
    }.items()
}

ICON = {
    "app_icon": (SQUARE_SIZE, 77, (
        "Mobile game app icon artwork: a golden magnifying lens seen from the "
        "front, inside the glass two simple warm glowing human profile "
        "silhouettes facing each other. The whole magnifying glass with its "
        "short golden handle is visible in the middle with a wide empty margin "
        "around it, on a plain uniform dark navy blue background. Clean bold "
        "shapes, premium 3D render, no text, no border."
    )),
}

_SHEET = (
    "Character expression sheet for a story game, six head-and-shoulders "
    "portraits of the same person in a grid of two rows and three columns on a "
    "plain dark navy background, consistent face, hair and clothes: neutral, "
    "happy, surprised, thoughtful, worried, friendly smile. The person: {}."
)

SHEETS = {
    name: ((1536, 1024), 21, _SHEET.format(person))
    for name, person in {
        "sheet_heroine": HEROINE,
        "sheet_cafe_guest": (
            "a man in his early thirties with short dark brown wavy hair, light "
            "stubble and a denim-blue button shirt"
        ),
        "sheet_cafe_companion": (
            "a woman around thirty with long dark curly hair and a red knitted "
            "sweater"
        ),
        "sheet_office_colleague": (
            "a young man with glasses, short black hair and a dark green sweater"
        ),
        "sheet_park_acquaintance": (
            "a man in his fifties with grey curly hair, round glasses and an "
            "olive green jacket"
        ),
    }.items()
}


def all_jobs():
    """Every picture as (name, size, seed, prompt)."""
    for case, (seed, setting, actions) in SCENES.items():
        for index, action in enumerate(actions, start=1):
            yield f"{case}_b{index}", SCENE_SIZE, seed, STYLE + setting + action
    for name, (size, seed, prompt) in PLACES.items():
        yield name, size, seed, PLACE_STYLE + prompt
    for group in (PORTRAITS, SHEETS):
        for name, (size, seed, prompt) in group.items():
            yield name, size, seed, STYLE + prompt
    for group in (MEDALS, ICON):
        for name, (size, seed, prompt) in group.items():
            yield name, size, seed, prompt
