import 'package:flutter/material.dart';

import '../../utils/api_end_points.dart';
import '../../utils/app_config.dart';
import '../../utils/network_service.dart';
import '../models/add_events_model/club_age_groups_model.dart';
import '../models/add_events_model/club_categories_model.dart';
import '../models/add_events_model/club_fences_model.dart';
import '../models/add_events_model/club_horses_model.dart';
import '../models/add_events_model/club_riders_model.dart';

enum LoadingType {
  getCategories,
  addCategory,
  getAgeGroups,
  addAgeGroup,
  getFences,
  addFence,
  getRiders,
  addRiders,
  getHorses,
  addHorses,
  addParticipants,
  addEvent
}

class ParticipantRow {
  String? riderName;
  int? riderId;

  String? horseName;
  String? horseEfi;

  bool get isValid =>
      riderId != null &&
      horseEfi != null &&
      riderId.toString().isNotEmpty &&
      horseEfi!.isNotEmpty;
}

class AddEventProvider extends ChangeNotifier {
  final pref = AppConfig().preferences;

  // -------------------------------------------------------------------
  // LOADING
  // -------------------------------------------------------------------
  bool isGetCategoriesLoading = false;
  bool isAddCategoryLoading = false;
  bool isGetAgeGroupsLoading = false;
  bool isAddAgeGroupLoading = false;
  bool isGetFencesLoading = false;
  bool isAddFenceLoading = false;
  bool isAddEventLoading = false;
  bool isGetRidersLoading = false;
  bool isAddRidersLoading = false;
  bool isGetHorsesLoading = false;
  bool isAddHorsesLoading = false;
  bool isAddParticipantsLoading = false;

  void _setLoading(bool value, {required LoadingType type}) {
    switch (type) {
      case LoadingType.getCategories:
        isGetCategoriesLoading = value;
        break;
      case LoadingType.addCategory:
        isAddCategoryLoading = value;
        break;
      case LoadingType.getAgeGroups:
        isGetAgeGroupsLoading = value;
        break;
      case LoadingType.addAgeGroup:
        isAddAgeGroupLoading = value;
        break;
      case LoadingType.getFences:
        isGetFencesLoading = value;
        break;
      case LoadingType.addFence:
        isAddFenceLoading = value;
        break;
      case LoadingType.addEvent:
        isAddEventLoading = value;
        break;
      case LoadingType.getRiders:
        isGetRidersLoading = value;
        break;
      case LoadingType.addRiders:
        isAddRidersLoading = value;
        break;
      case LoadingType.getHorses:
        isGetHorsesLoading = value;
        break;
      case LoadingType.addHorses:
        isAddHorsesLoading = value;
        break;
      case LoadingType.addParticipants:
        isAddParticipantsLoading = value;
        break;
    }
    notifyListeners();
  }

  // -------------------------------------------------------------------
  // GET CLUB CATEGORY DATA
  // -------------------------------------------------------------------
  List<ClubCategories>? clubCategories = [];

  Future<void> fetchClubCategories(BuildContext context, int clubId) async {
    _setLoading(true, type: LoadingType.getCategories);

    try {
      final data =
          await NetworkService.get(ApiEndpoints.clubCategoriesApiUrl(clubId));

      if (data["status"] == true) {
        final model =
            ClubCategoriesModel.fromJson(Map<String, dynamic>.from(data));
        clubCategories = model.data?.categories ?? [];
      } else {
        AppConfig().showSnackBar(context, data["message"], isError: true);
      }
    } catch (e) {
      AppConfig().showSnackBar(context, "Error $e", isError: true);
    }

    _setLoading(false, type: LoadingType.getCategories);
  }

  // -------------------------------------------------------------------
  // GET CLUB AGE GROUPS DATA
  // -------------------------------------------------------------------
  List<ClubAgeGroups>? clubAgeGroups = [];

  Future<void> fetchClubAgeGroups(BuildContext context, int clubId) async {
    _setLoading(true, type: LoadingType.getAgeGroups);

    try {
      final data =
          await NetworkService.get(ApiEndpoints.clubAgeGroupsApiUrl(clubId));

      if (data["status"] == true) {
        final model =
            ClubAgeGroupsModel.fromJson(Map<String, dynamic>.from(data));
        clubAgeGroups = model.data?.agegroups ?? [];
      } else {
        AppConfig().showSnackBar(context, data["message"], isError: true);
      }
    } catch (e) {
      AppConfig().showSnackBar(context, "Error $e", isError: true);
    }

    _setLoading(false, type: LoadingType.getAgeGroups);
  }

  // -------------------------------------------------------------------
  // GET CLUB AGE GROUPS DATA
  // -------------------------------------------------------------------
  List<ClubFences>? clubFences = [];

  Future<void> fetchClubFences(BuildContext context, int clubId) async {
    _setLoading(true, type: LoadingType.getFences);

    try {
      final data =
          await NetworkService.get(ApiEndpoints.clubFencesApiUrl(clubId));

      if (data["status"] == true) {
        final model = ClubFencesModel.fromJson(Map<String, dynamic>.from(data));
        clubFences = model.data?.fences ?? [];
      } else {
        AppConfig().showSnackBar(context, data["message"], isError: true);
      }
    } catch (e) {
      AppConfig().showSnackBar(context, "Error $e", isError: true);
    }

    _setLoading(false, type: LoadingType.getFences);
  }

  // -------------------------------------------------------------------
  // GET CLUB RIDERS DATA
  // -------------------------------------------------------------------
  List<ClubRider>? clubRiders = [];

  Future<void> fetchClubRiders(BuildContext context, int clubId) async {
    _setLoading(true, type: LoadingType.getRiders);

    try {
      final data =
          await NetworkService.get(ApiEndpoints.clubRidersApiUrl(clubId));

      if (data["status"] == true) {
        final model = ClubRidersModel.fromJson(Map<String, dynamic>.from(data));
        clubRiders = model.data?.rider ?? [];
      } else {
        AppConfig().showSnackBar(context, data["message"], isError: true);
      }
    } catch (e) {
      AppConfig().showSnackBar(context, "Error $e", isError: true);
    }

    _setLoading(false, type: LoadingType.getRiders);
  }

  // -------------------------------------------------------------------
  // GET CLUB HORSES DATA
  // -------------------------------------------------------------------
  List<ClubHorses>? clubHorses = [];

  Future<void> fetchClubHorses(BuildContext context, int clubId) async {
    _setLoading(true, type: LoadingType.getHorses);

    try {
      final data =
          await NetworkService.get(ApiEndpoints.clubHorsesApiUrl(clubId));

      if (data["status"] == true) {
        final model = ClubHorsesModel.fromJson(Map<String, dynamic>.from(data));
        clubHorses = model.data?.horses ?? [];
      } else {
        AppConfig().showSnackBar(context, data["message"], isError: true);
      }
    } catch (e) {
      AppConfig().showSnackBar(context, "Error $e", isError: true);
    }

    _setLoading(false, type: LoadingType.getHorses);
  }

  // -------------------------------------------------------------------
  // ADD CLUB CATEGORY TO API
  // -------------------------------------------------------------------
  final TextEditingController categoryNameController = TextEditingController();

  Future<void> submitClubCategory({
    required BuildContext context,
    required int clubId,
  }) async {
    _setLoading(true, type: LoadingType.addCategory);

    final payload = {
      "club_id": clubId,
      "category_name": categoryNameController.text,
    };

    debugPrint("PAYLOAD : $payload");

    try {
      final res = await NetworkService.post(
        ApiEndpoints.addClubCategoryApiUrl(),
        payload,
      );

      bool isSuccess(dynamic res) {
        return res["status"] == true || res["status"] == "success";
      }

      if (isSuccess(res)) {
        categoryNameController.clear();

        Navigator.pop(context);

        AppConfig()
            .showSnackBar(context, res["message"] ?? "Submitted Successfully!");
        await fetchClubCategories(context, clubId);
      } else {
        AppConfig().showSnackBar(context, res["message"], isError: true);
      }
    } catch (e) {
      AppConfig().showSnackBar(context, "Error $e", isError: true);
    }

    _setLoading(false, type: LoadingType.addCategory);
  }

  // -------------------------------------------------------------------
  // ADD CLUB AGE GROUP TO API
  // -------------------------------------------------------------------
  final TextEditingController ageGroupFromController = TextEditingController();
  final TextEditingController ageGroupToController = TextEditingController();

  Future<void> submitAgeGroup(
      {required BuildContext context, required int clubId}) async {
    _setLoading(true, type: LoadingType.addAgeGroup);

    final payload = {
      "club_id": clubId,
      "age_from": ageGroupFromController.text,
      "age_to": ageGroupToController.text,
    };

    debugPrint("PAYLOAD : $payload");

    try {
      final res = await NetworkService.post(
        ApiEndpoints.addClubAgeGroupApiUrl(),
        payload,
      );

      bool isSuccess(dynamic res) {
        return res["status"] == true || res["status"] == "success";
      }

      if (isSuccess(res)) {
        ageGroupFromController.clear();
        ageGroupToController.clear();

        Navigator.pop(context);

        AppConfig()
            .showSnackBar(context, res["message"] ?? "Submitted Successfully!");
        await fetchClubAgeGroups(context, clubId);
      } else {
        AppConfig().showSnackBar(context, res["message"], isError: true);
      }
    } catch (e) {
      AppConfig().showSnackBar(context, "Error $e", isError: true);
    }

    _setLoading(false, type: LoadingType.addAgeGroup);
  }

  // -------------------------------------------------------------------
  // ADD CLUB FENCE TO API
  // -------------------------------------------------------------------
  final TextEditingController fenceController = TextEditingController();

  Future<void> submitFence(
      {required BuildContext context, required int clubId}) async {
    _setLoading(true, type: LoadingType.addFence);

    final payload = {
      "club_id": clubId,
      "fence_number": fenceController.text,
    };

    debugPrint("PAYLOAD : $payload");

    try {
      final res =
          await NetworkService.post(ApiEndpoints.addClubFenceApiUrl(), payload);

      bool isSuccess(dynamic res) {
        return res["status"] == true || res["status"] == "success";
      }

      if (isSuccess(res)) {
        fenceController.clear();

        Navigator.pop(context);

        AppConfig()
            .showSnackBar(context, res["message"] ?? "Submitted Successfully!");
        await fetchClubFences(context, clubId);
      } else {
        AppConfig().showSnackBar(context, res["message"], isError: true);
      }
    } catch (e) {
      AppConfig().showSnackBar(context, "Error $e", isError: true);
    }

    _setLoading(false, type: LoadingType.addFence);
  }

  // -------------------------------------------------------------------
  // ADD CLUB RIDER TO API
  // -------------------------------------------------------------------

  final TextEditingController riderNameController = TextEditingController();
  final TextEditingController riderEfiIdController = TextEditingController();
  TextEditingController riderDobController = TextEditingController();
  String? selectedRiderGender;

  Future<void> submitClubRider({
    required BuildContext context,
    required int clubId,
  }) async {
    _setLoading(true, type: LoadingType.addRiders);

    final payload = {
      "club_id": clubId,
      "name": riderNameController.text,
      "efi_id": riderEfiIdController.text,
      "date_of_birth": riderDobController.text,
      "gender": selectedRiderGender,
    };

    debugPrint("PAYLOAD : $payload");

    try {
      final res = await NetworkService.post(
        ApiEndpoints.addClubRiderApiUrl(),
        payload,
      );

      bool isSuccess(dynamic res) {
        return res["status"] == true || res["status"] == "success";
      }

      if (isSuccess(res)) {
        riderNameController.clear();
        riderEfiIdController.clear();
        selectedRiderGender = "";
        riderDobController.clear();

        Navigator.pop(context);

        AppConfig()
            .showSnackBar(context, res["message"] ?? "Submitted Successfully!");
        await fetchClubRiders(context, clubId);
      } else {
        AppConfig().showSnackBar(context, res["message"], isError: true);
      }
    } catch (e) {
      AppConfig().showSnackBar(context, "Error $e", isError: true);
    }

    _setLoading(false, type: LoadingType.addRiders);
  }

  // -------------------------------------------------------------------
  // ADD CLUB HORSE TO API
  // -------------------------------------------------------------------
  final TextEditingController horseNameController = TextEditingController();
  final TextEditingController horseEfiIdController = TextEditingController();
  final TextEditingController horseDobController = TextEditingController();
  final TextEditingController horseColorController = TextEditingController();
  String? selectedHorseGender;
  String? selectedHorseNominee;

  Future<void> submitHorse({
    required BuildContext context,
    required int clubId,
  }) async {
    _setLoading(true, type: LoadingType.addHorses);

    final payload = {
      "club_id": clubId,
      "name": horseNameController.text,
      "efi_id": horseEfiIdController.text,
      "date_of_birth": horseDobController.text,
      "gender": selectedHorseGender,
      "color": horseColorController.text,
      "nominee": selectedHorseNominee,
    };

    debugPrint("PAYLOAD : $payload");

    try {
      final res = await NetworkService.post(
        ApiEndpoints.addClubHorseApiUrl(),
        payload,
      );

      bool isSuccess(dynamic res) {
        return res["status"] == true || res["status"] == "success";
      }

      if (isSuccess(res)) {
        horseNameController.clear();
        horseEfiIdController.clear();
        horseDobController.clear();
        horseColorController.clear();
        selectedHorseGender = "";

        Navigator.pop(context);

        AppConfig()
            .showSnackBar(context, res["message"] ?? "Submitted Successfully!");
        await fetchClubHorses(context, clubId);
      } else {
        AppConfig().showSnackBar(context, res["message"], isError: true);
      }
    } catch (e) {
      AppConfig().showSnackBar(context, "Error $e", isError: true);
    }

    _setLoading(false, type: LoadingType.addHorses);
  }

  // -------------------------------------------------------------------
  // ADD Participant TO API
  // -------------------------------------------------------------------

  // ---------------- PARTICIPANTS STATE ----------------
  List<ParticipantRow> participantRows = [];

  void initParticipantRows() {
    participantRows = [ParticipantRow()];
    notifyListeners();
  }

  Set<String> get selectedRiderNames {
    return participantRows
        .map((e) => e.riderName)
        .where((e) => e != null && e.isNotEmpty)
        .cast<String>()
        .toSet();
  }

  List<String> getAvailableRidersForRow(int index) {
    final currentRow = participantRows[index];

    // Get all other selected riders
    final selectedInOtherRows = participantRows
        .asMap()
        .entries
        .where((e) => e.key != index)
        .map((e) => e.value.riderName)
        .where((name) => name != null && name.isNotEmpty)
        .cast<String>()
        .toSet();

    // All riders from API
    final allRiders = clubRiders?.map((e) => e.name ?? "").toSet() ?? {};

    // Remove riders selected in other rows
    final availableRiders = allRiders.difference(selectedInOtherRows).toList();

    // If current row has a selected value, make sure it’s included exactly once
    if (currentRow.riderName != null &&
        currentRow.riderName!.isNotEmpty &&
        !availableRiders.contains(currentRow.riderName)) {
      availableRiders.insert(0, currentRow.riderName!);
    }

    return availableRiders;
  }

  void updateParticipantRider(int index, String? name) {
    final rider = clubRiders?.firstWhere(
      (e) => e.name == name,
    );

    participantRows[index]
      ..riderName = name
      ..riderId = rider?.riderId;

    notifyListeners();
  }

  void updateParticipantHorse(int index, String? name) {
    final horse = clubHorses?.firstWhere(
      (e) => e.name == name,
    );

    participantRows[index]
      ..horseName = name
      ..horseEfi = horse?.efiId;

    notifyListeners();
  }

  void addParticipantRow(int index) {
    if (index != participantRows.length - 1) return;

    if (!participantRows[index].isValid) return;

    participantRows.add(ParticipantRow());
    notifyListeners();
  }

  void removeParticipantRow(int index) {
    if (participantRows.length == 1) return; // safety

    participantRows.removeAt(index);
    notifyListeners();
  }

  bool isLastRow(int index) => index == participantRows.length - 1;

  bool get canSubmitParticipants =>
      participantRows.isNotEmpty && participantRows.every((row) => row.isValid);

  Future<void> submitParticipant({
    required BuildContext context,
    required int clubId,
    required int eventId,
    required int categoryId,
  }) async {
    _setLoading(true, type: LoadingType.addParticipants);

    final payload = {
      "club_id": clubId,
      "event_id": eventId,
      "category_id": categoryId,
      "participants": participantRows
          .where((e) => e.isValid)
          .map(
            (e) => {
              "rider_id": e.riderId,
              "horse_efi": e.horseEfi?.toString(),
            },
          )
          .toList(),
    };

    debugPrint("========== API PAYLOAD ==========");
    debugPrint(payload.toString());
    debugPrint("==================================");

    try {
      final res = await NetworkService.post(
        ApiEndpoints.addParticipantsApiUrl(),
        payload,
      );

      if (res["success"] == true) {
        AppConfig().showSnackBar(
          context,
          "Participants added successfully!",
        );
        initParticipantRows();
      } else {
        AppConfig().showSnackBar(
          context,
          res["message"],
          isError: true,
        );
      }
    } catch (e) {
      AppConfig().showSnackBar(context, "Error $e", isError: true);
    }

    _setLoading(false, type: LoadingType.addParticipants);
  }

  // -------------------------------------------------------------------
  // ADD CLUB EVENT TO API
  // -------------------------------------------------------------------
  Future<void> submitEvent(
      {required BuildContext context,
      required Map<String, dynamic> payload}) async {
    _setLoading(true, type: LoadingType.addEvent);

    try {
      debugPrint("EVENT PAYLOAD: $payload");

      final res =
          await NetworkService.post(ApiEndpoints.addClubEventApiUrl(), payload);

      if (res["status"] == "success") {
        AppConfig().showSnackBar(context, "Event created successfully!");
      } else {
        AppConfig()
            .showSnackBar(context, res["message"] ?? "Error", isError: true);
      }
    } catch (e) {
      AppConfig().showSnackBar(context, "Error: $e", isError: true);
    } finally {
      _setLoading(false, type: LoadingType.addEvent);
    }
  }

  @override
  void dispose() {
    categoryNameController.dispose();
    ageGroupFromController.dispose();
    ageGroupToController.dispose();
    riderNameController.dispose();
    riderEfiIdController.dispose();
    riderDobController.dispose();
    horseNameController.dispose();
    horseEfiIdController.dispose();
    horseDobController.dispose();
    horseColorController.dispose();
    super.dispose();
  }
}
