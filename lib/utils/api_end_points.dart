import 'dart:math';

class ApiEndpoints {
  static const String baseUrl = "https://admin.cavalink.in/api";
  // "https://cavalink.in/api";

  static String dashboardApiUrl() => "$baseUrl/getEventsOverview";

  static String loginApiUrl() => "$baseUrl/club_login";

  static String eventsApiUrl(int clubId) => "$baseUrl/getHorseEvents/$clubId";

  static String categoriesApiUrl(int eventId) =>
      "$baseUrl/getEventCategory/$eventId";

  static String participantsApiUrl(int eventId, int categoryId) =>
      "$baseUrl/getEventParticipants/$eventId/category/$categoryId";

  static String allParticipantsApiUrl(
          int clubId, int eventId, int categoryId) =>
      "$baseUrl/getClubEventParticipants/$clubId/event/$eventId/category/$categoryId";

  static String submitFenceApiUrl() => "$baseUrl/submitParticipantResult";

  static String participantScoreApiUrl(int eventId, int categoryId) =>
      "$baseUrl/getEventParticipantsScore/$eventId/category/$categoryId";

  static String clubCategoriesApiUrl(int clubId) =>
      "$baseUrl/getClubCategorys/$clubId";

  static String addClubCategoryApiUrl() => "$baseUrl/addClubCategory";

  static String clubAgeGroupsApiUrl(int clubId) =>
      "$baseUrl/getClubAgeGroups/$clubId";

  static String addClubAgeGroupApiUrl() => "$baseUrl/addClubAgeGroup";

  static String clubFencesApiUrl(int clubId) =>
      "$baseUrl/getClubFences/$clubId";

  static String addClubFenceApiUrl() => "$baseUrl/addClubFences";

  static String addClubEventApiUrl() => "$baseUrl/addClubEvent";

  static String clubRidersApiUrl(int clubId) => "$baseUrl/getClubRider/$clubId";

  static String addClubRiderApiUrl() => "$baseUrl/addClubRider";

  static String clubHorsesApiUrl(int clubId) => "$baseUrl/getClubHorse/$clubId";

  static String addClubHorseApiUrl() => "$baseUrl/addClubHorse";

  static String addParticipantsApiUrl() => "$baseUrl/addEventParticipants";
}
