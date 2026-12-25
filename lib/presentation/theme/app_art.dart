import '../../domain/achievements.dart';
import '../../domain/game_case.dart';

/// Artwork that belongs to the interface. Pictures of story moments are
/// referred to by the cases instead.
abstract final class AppArt {
  static const home = 'assets/art/hero_home.webp';
  static const debrief = 'assets/art/hero_debrief.webp';
  static const avatar = 'assets/art/hero_avatar.webp';
  static const cityMap = 'assets/art/city_map.webp';

  static String place(CaseLocation location) => switch (location) {
    CaseLocation.cafe => 'assets/art/place_cafe.webp',
    CaseLocation.office => 'assets/art/place_office.webp',
    CaseLocation.park => 'assets/art/place_park.webp',
  };

  static String medal(Achievement achievement) => switch (achievement) {
    Achievement.firstCase => 'assets/art/medal_first_case.webp',
    Achievement.cafe => 'assets/art/medal_cafe.webp',
    Achievement.office => 'assets/art/medal_office.webp',
    Achievement.park => 'assets/art/medal_park.webp',
    Achievement.observation => 'assets/art/medal_observation.webp',
    Achievement.uncertainty => 'assets/art/medal_uncertainty.webp',
    Achievement.context => 'assets/art/medal_context.webp',
    Achievement.response => 'assets/art/medal_response.webp',
    Achievement.allCases => 'assets/art/medal_all_cases.webp',
  };

  static List<String> get all => [
    home,
    debrief,
    avatar,
    cityMap,
    ...CaseLocation.values.map(place),
    ...Achievement.values.map(medal),
  ];
}
