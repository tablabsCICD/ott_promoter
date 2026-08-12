class ApiConstant {
  /* static const String baseUrl =
      "http://ec2-13-201-5-93.ap-south-1.compute.amazonaws.com:8080/ott/";
     
 */

  static const String baseUrl = "https://filmytell.com/ott/";

  static String login = "${baseUrl}auth/two-step/login";
  static String verifyTwoStepOtp = "${baseUrl}auth/two-step/verify-otp";

  static String sendOTP(mobileNum) =>
      "${baseUrl}userNew/SendOTPOnMobile?mobileNumber=$mobileNum";
  static String verifyOTP(mobileNum, otp) =>
      "${baseUrl}userNew/VerifyOtpJWT?mobileNumber=$mobileNum&otp=$otp";

  static String getPromoterByUserId(id) =>
      "${baseUrl}api/Promoters/getByUserId?userId=$id";
  static String getPromoterByPromoterId(id) =>
      "${baseUrl}api/Promoters/getById?id=$id";
  static String updatePromoter(int promoterId) =>
      "${baseUrl}api/updatePromoter/$promoterId";
  static String promoterAndroidVersionControl =
      "${baseUrl}api/promoterAndroidVersionControl";
  static String latestPromoterAndroidVersionControl =
      "${baseUrl}api/GetLatestPromoterAndroidVersionControl";
  static String promoterAndroidVersionControlList(int page, int size) =>
      "${baseUrl}api/promoterAndroidVersionControl?page=$page&size=$size";
  static String promoterIosVersionControl =
      "${baseUrl}api/promoterIosVersionControl";
  static String latestPromoterIosVersionControl =
      "${baseUrl}api/GetLatestPromoterIosVersionControl";
  static String promoterIosVersionControlList(int page, int size) =>
      "${baseUrl}api/promoterIosVersionControl?page=$page&size=$size";
  static String latestAccessControlByPromoterLevel(String promoterLevel) =>
      "${baseUrl}AccessControl/latestByPromoterLevel?promoterLevel=${Uri.encodeQueryComponent(promoterLevel)}";
  static String activePromoterPercentageByLevel(String promoterLevel) =>
      "${baseUrl}api/PromotersPercentageRate/getActiveByLevelOrPromoter?level=${Uri.encodeQueryComponent(promoterLevel)}";
  static String getPromoterListByPromoterId(id, search, level) =>
      "${baseUrl}api/promotersLineCharts/promoterByPromoterIdAndSearch?promoterId=$id&search=$search&level=$level";
  static String getUsersByPromoterCode(code) =>
      "${baseUrl}user/getUsersByPromoterReferralCode2?refferedBy=$code";
  static String getPromotersByPromoterCode(code) =>
      "${baseUrl}user/getPromotersByPromoterReferralCode2?refferedBy=$code";

//dashboard count with location filter
  static String dashboardCountLocationFilter(
          id, nation, state, district, taluka) =>
      "${baseUrl}api/promotersLineChartsLocation/AllCount?promoterId=$id&nation=$nation&state=$state&district=$district&taluka=$taluka";

  // TODO: Backend team must implement this promoter-scoped dashboard endpoint.
  static String promoterDashboardOverview({
    required int userId,
    required int promoterId,
  }) =>
      Uri.parse('${baseUrl}api/promoter-dashboard/overview')
          .replace(queryParameters: {
        'userId': '$userId',
        'promoterId': '$promoterId',
      }).toString();

  // static String dashboardCount(id) =>
  //     "${baseUrl}api/promotersLineCharts/AllCount?promoterId=$id";
  // static String userCountChart(
  //         id, isYear, isMonth, isWeek, startdate, enddate) =>
  //     '${baseUrl}api/promotersLineCharts/promoterCountChart?promoterId=$id&isYear=$isYear&isMonth=$isMonth&isWeek=$isWeek';
  static String getSettlementsByUserId(id) =>
      '${baseUrl}api/settelment/user/$id';
  static String getPromoterSettlementList({
    required int promoterId,
    required String promoterLevel,
    required int page,
    required int size,
  }) =>
      Uri.parse('${baseUrl}api/settlements/promoter/$promoterId')
          .replace(queryParameters: {
        'level': promoterLevel,
        'page': '$page',
        'size': '$size',
      }).toString();
  static String getLegacySettlementsByPromoter({
    required int userId,
    required int promoterId,
    required String promoterLevel,
    required int page,
    required int size,
  }) =>
      '${baseUrl}api/settelment/user/$userId?promoterId=$promoterId&promoterLevel=${Uri.encodeQueryComponent(promoterLevel)}&page=$page&size=$size';

//add promoter
  static String savePromoter = '${baseUrl}api/savePromoters';
  static String savePromoterWithUserNew =
      '${baseUrl}userNew/savePromotersNew/newUser';

  static String getAllPromoter = "${baseUrl}api/Promoters/getAllActive";
  static String getPromotersByLevel(String level) =>
      "${baseUrl}api/getPromotersByLevel/${Uri.encodeComponent(level)}";
  static String getUserListByPromoterId(id) =>
      "${baseUrl}api/promotersLineCharts/userByPromoterId?promoterId=$id";
  static String getContentPurchasedByUserId(
    id, {
    String? filter,
    String? contentTab,
  }) =>
      Uri.parse("${baseUrl}api/filter/%7BuserId%7D").replace(queryParameters: {
        'userId': '$id',
        if (filter?.trim().isNotEmpty == true) 'filter': filter!.trim(),
        if (contentTab?.trim().isNotEmpty == true)
          'contentTab': contentTab!.trim(),
      }).toString();
  static String fetchLang = "${baseUrl}api/Languages/getAll";
  static String reportingPromoterApi(level, location) =>
      "${baseUrl}api/getByLevelAndLocation?level=$level&location=$location";

  static String registration = '${baseUrl}userNew/RegisterUser';
  static String getAllUser = "${baseUrl}user/getAllActiveUsers";
  static String editUserById = "${baseUrl}user/updateUserBy/%7Bid%7D";
  static String getUserById(id) => "${baseUrl}user/getUser/$id";
  static String deleteUserById(id) => "${baseUrl}user/deleteUserBy/$id";
  static String searchUser(char) => "${baseUrl}user/search?search=$char";

  static String userTransactionApi(
    userId,
    searchKey, {
    String status = '',
    String type = '',
  }) =>
      Uri.parse(
        "${baseUrl}api/promoter/list",
      ).replace(queryParameters: {
        'userId': '$userId',
        'search': '$searchKey',
        'status': status,
        'type': type,
      }).toString();
  // TODO: Replace this temporary promoter summary API with the final backend endpoint.
  static String promoterTransactionSummary(userId, startDate, endDate) =>
      Uri.parse("${baseUrl}ott/api/promoter-transactions/summary")
          .replace(queryParameters: {
        'userId': '$userId',
        if (startDate != null) 'startDate': '$startDate',
        if (endDate != null) 'endDate': '$endDate',
      }).toString();
  static String promoterTransactionSettlementReport({
    required int transactionId,
    required int userId,
    required int promoterId,
    String? settlementBatchReference,
    String? fromDate,
    String? toDate,
  }) =>
      Uri.parse(
        '${baseUrl}api/promoter-transactions/settlement-report/$transactionId',
      ).replace(queryParameters: {
        'userId': '$userId',
        'promoterId': '$promoterId',
        if (settlementBatchReference?.trim().isNotEmpty == true)
          'settlementBatchReference': settlementBatchReference!.trim(),
        if (fromDate?.trim().isNotEmpty == true) 'fromDate': fromDate!.trim(),
        if (toDate?.trim().isNotEmpty == true) 'toDate': toDate!.trim(),
      }).toString();
  static String transactionRevenueGraph(
          userId, startDate, endDate, isYear, isMonth, isWeek) =>
      "${baseUrl}api/promoter/graph?userId=$userId&startDate=$startDate&endDate=$endDate&isYear=$isYear&isMonth=$isMonth&isWeek=$isWeek";

  static String promoterRevenueGraphByUserid(
          userId, startDate, endDate, isYear, isMonth, isWeek) =>
      '${baseUrl}api/settelmentGraph/promoterRevenueByUserId?userId=$userId&startDate=$startDate&endDate=$endDate&isYear=$isYear&isMonth=$isMonth&isWeek=$isMonth';

  // dashboard cards graph

  //dashboard car - user count
  static String usersOnboardedGraphWithLocationByPromoterId(
    promoterId,
    startDate,
    endDate,
    isYear,
    isMonth,
    isWeek,
    nation,
    state,
    district,
    taluka,
  ) =>
      '${baseUrl}api/promotersLineChartsLocation/userCountChart?promoterId=$promoterId&startDate=$startDate&endDate=$endDate&isYear=$isYear&isMonth=$isMonth&isWeek=$isWeek&nation=$nation&state=$state&district=$district&taluka=$taluka';

//dashboard card - movies promoted
  static String totalIncentiveGraphWithLocationByUserId(
    userId,
    startDate,
    endDate,
    isYear,
    isMonth,
    isWeek,
    nation,
    state,
    district,
    taluka,
  ) =>
      Uri.parse(
        '${baseUrl}api/promotersLineChartsLocation/promoterMovieIncentiveByUserIdOnlySelf',
      ).replace(queryParameters: {
        'userId': '$userId',
        if (startDate != null) 'startDate': '$startDate',
        if (endDate != null) 'endDate': '$endDate',
        'isYear': '$isYear',
        'isMonth': '$isMonth',
        'isWeek': '$isWeek',
        if (nation != null) 'nation': '$nation',
        if (state != null) 'state': '$state',
        if (district != null) 'district': '$district',
        if (taluka != null) 'taluka': '$taluka',
      }).toString();

  // dashboard card - movies promoted
  // static String totalSalesGraphWithLocationByPromoterId(
  //   promoterId,
  //   startDate,
  //   endDate,
  //   isYear,
  //   isMonth,
  //   isWeek,
  //   nation,
  //   state,
  //   district,
  //   taluka,
  // ) =>
  //     '${baseUrl}api/promotersLineChartsLocation/moviePurchaseCountChart?promoterId=$promoterId&startDate=$startDate&endDate=$endDate&isYear=$isYear&isMonth=$isMonth&isWeek=$isWeek&nation=$nation&state=$state&district=$district&taluka=$taluka';

  // //dashboard card - total user incentive
  // static String totalUserIncentiveGraphWithLocationByUserId(
  //   userId,
  //   startDate,
  //   endDate,
  //   isYear,
  //   isMonth,
  //   isWeek,
  //   nation,
  //   state,
  //   district,
  //   taluka,
  // ) =>
  //     '${baseUrl}api/promotersLineChartsLocation/userOnboardingIncentiveByUserIdOnlySelf?userId=$userId&startDate=$startDate&endDate=$endDate&isYear=$isYear&isMonth=$isMonth&isWeek=$isWeek&nation=$nation&state=$state&district=$district&taluka=$taluka';

  // //dashboard card - total movies incentive
  // static String totalMoviesIncentiveWithLocation(
  //   userId,
  //   startDate,
  //   endDate,
  //   isYear,
  //   isMonth,
  //   isWeek,
  //   nation,
  //   state,
  //   district,
  //   taluka,
  // ) =>
  //     '${baseUrl}api/promotersLineChartsLocation/promoterMovieIncentiveByUserIdOnlySelf?userId=$userId&startDate=$startDate&endDate=$endDate&isYear=$isYear&isMonth=$isMonth&isWeek=$isWeek&nation=$nation&state=$state&district=$district&taluka=$taluka';

  //dashboard card - total Taluka level promoters

  static String totalTalukaPromoterGraphWithLocationByPromoterId(
    promoterId,
    startDate,
    endDate,
    isYear,
    isMonth,
    isWeek,
    nation,
    state,
    district,
    taluka,
  ) =>
      '${baseUrl}api/promotersLineChartsLocation/promoterCountChartTaluka?promoterId=$promoterId&startDate=$startDate&endDate=$endDate&isYear=$isYear&isMonth=$isMonth&isWeek=$isWeek&nation=$nation&state=$state&district=$district&taluka=$taluka';

  //dashboard card - total District level promoters

  static String totalDistrictPromoterGraphWithLocationByPromoterId(
    promoterId,
    startDate,
    endDate,
    isYear,
    isMonth,
    isWeek,
    nation,
    state,
    district,
    taluka,
  ) =>
      '${baseUrl}api/promotersLineChartsLocation/promoterCountChartDistrict?promoterId=$promoterId&startDate=$startDate&endDate=$endDate&isYear=$isYear&isMonth=$isMonth&isWeek=$isWeek&nation=$nation&state=$state&district=$district&taluka=$taluka';

  //dashboard card - total State level promoters

  static String totalStatePromoterGraphWithLocationByPromoterId(
    promoterId,
    startDate,
    endDate,
    isYear,
    isMonth,
    isWeek,
    nation,
    state,
    district,
    taluka,
  ) =>
      '${baseUrl}api/promotersLineChartsLocation/promoterCountChartState?promoterId=$promoterId&startDate=$startDate&endDate=$endDate&isYear=$isYear&isMonth=$isMonth&isWeek=$isWeek&nation=$nation&state=$state&district=$district&taluka=$taluka';

  // static String usersOnboardedGraphByPromoterId(
  //         promoterId, startDate, endDate, isYear, isMonth, isWeek) =>
  //     '${baseUrl}api/promotersLineCharts/userCountChart?promoterId=$promoterId&startDate=$startDate&endDate=$endDate&isYear=$isYear&isMonth=$isMonth&isWeek=$isWeek';

  // static String totalSalesGraphByPromoterId(
  //         promoterId, startDate, endDate, isYear, isMonth, isWeek) =>
  //     '${baseUrl}api/promotersLineCharts/moviePurchaseCountChart?promoterId=$promoterId&startDate=$startDate&endDate=$endDate&isYear=$isYear&isMonth=$isMonth&isWeek=$isWeek';
  // static String totalIncentiveGraphByUserId(
  //         userId, startDate, endDate, isYear, isMonth, isWeek) =>
  //     '${baseUrl}api/settelmentGraph/promoterRevenueByUserIdOnlySelf?userId=$userId&startDate=$startDate&endDate=$endDate&isYear=$isYear&isMonth=$isMonth&isWeek=$isWeek';
  static String totalMoviesIncentive(
          userId, startDate, endDate, isYear, isMonth, isWeek) =>
      '${baseUrl}api/promotersLineCharts/promoterMovieIncentiveByUserIdOnlySelf?userId=$userId&&startDate=$startDate&endDate=$endDate&isYear=$isYear&isMonth=$isMonth&isWeek=$isWeek';

  // static String totalRevenueGraphByUserId(
  //         userId, startDate, endDate, isYear, isMonth, isWeek) =>
  //     '${baseUrl}api/promoter/graph?userId=$userId&startDate=$startDate&endDate=$endDate&isYear=$isYear&isMonth=$isMonth&isWeek=$isWeek';
  static String totalRevenueGraphByUserIdWithLocation(userId, startDate,
          endDate, isYear, isMonth, isWeek, nation, state, district, taluka) =>
      '${baseUrl}api/promotersLineChartsLocation/promoter/graph?userId=$userId&startDate=$startDate&endDate=$endDate&isYear=$isYear&isMonth=$isMonth&isWeek=$isWeek&nation=$nation&state=$state&district=$district&taluka=$taluka';

  // static String totalTalukaPromoterGraphByPromoterId(
  //         promoterId, startDate, endDate, isYear, isMonth, isWeek) =>
  //     '${baseUrl}api/promotersLineCharts/promoterCountChartTaluka?promoterId=$promoterId&startDate=$startDate&endDate=$endDate&isYear=$isYear&isMonth=$isMonth&isWeek=$isWeek';
  // static String totalDistrictPromoterGraphByPromoterId(
  //         promoterId, startDate, endDate, isYear, isMonth, isWeek) =>
  //     '${baseUrl}api/promotersLineCharts/promoterCountChartDistrict?promoterId=$promoterId&startDate=$startDate&endDate=$endDate&isYear=$isYear&isMonth=$isMonth&isWeek=$isWeek';
  // static String totalStatePromoterGraphByPromoterId(
  //         promoterId, startDate, endDate, isYear, isMonth, isWeek) =>
  //     '${baseUrl}api/promotersLineCharts/promoterCountChartState?promoterId=$promoterId&startDate=$startDate&endDate=$endDate&isYear=$isYear&isMonth=$isMonth&isWeek=$isWeek';
  static String allPromotersRevenueByUserId(
          userId, startDate, endDate, isYear, isMonth, isWeek) =>
      '${baseUrl}api/settelmentGraph/AllPromotersRevenueForPromoter?userId=$userId&startDate=$startDate&endDate=$endDate&isYear=$isYear&isMonth=$isMonth&isWeek=$isWeek';
//
  //ticket raised
  static String getTicketRaisedForPromoter(userId, isResolved) =>
      "${baseUrl}api/TicketRaised/getTicketRaisedForPromoter?userId=$userId&isResolved=$isResolved";
  static String updateTicketStatus(ticketId) =>
      '${baseUrl}api/TicketRaised/update/$ticketId';
  static String addTicket = '${baseUrl}api/TicketRaised/add';
  static String legalDocumentUrls = '${baseUrl}api/legal/document-urls';
  static String getUserPushNotifications({
    required int userId,
    required int pageNo,
    required int pageSize,
  }) =>
      Uri.parse('${baseUrl}api/notifications/user/$userId/push')
          .replace(queryParameters: {
        'pageNo': '$pageNo',
        'pageSize': '$pageSize',
      }).toString();

  // static String savePromoter = '${baseUrl}user/RegisterUser';
  // static String editPromoterById = "${baseUrl}user/updateUserBy/%7Bid%7D";
  // static String getAllPromoter = "${baseUrl}Notifications/getAllNotifications";
  // static String getPromoterById(id) => "${baseUrl}user/getUser/$id";
  // static String deletePromoterById(id) => "${baseUrl}user/getUser/$id";
  // static String getPromoterByStatus(status) =>
  //     "${baseUrl}api/content/filter/status?approvalStatus=$status";

  static String uploadDocument = "${baseUrl}api/documents/upload";
  static String uploadImg = uploadDocument;
  static String dashboardData = "${baseUrl}api/filter/content-list/type?";

  // Forgot-password endpoints are currently hosted on filmytell.in, unlike the
  // rest of this app's filmytell.com API. Keep this explicit until the backend
  // exposes a single canonical host.
  static const String forgotPasswordBaseUrl = 'https://filmytell.in/ott/';

  static Uri forgotPassword(String mobile) => Uri.parse(
          '${forgotPasswordBaseUrl}user/forgotPassword/findUserAndSendOTP')
      .replace(queryParameters: {'mobileNumber': mobile});

  static Uri verifyForgotPasswordOtp(String mobile, String otp) =>
      Uri.parse('${forgotPasswordBaseUrl}user/verifyOTP').replace(
        queryParameters: {'mobileNumber': mobile, 'otp': otp},
      );

  static Uri resetForgotPassword({
    required String mobile,
    required String username,
    required String password,
  }) =>
      Uri.parse('${forgotPasswordBaseUrl}user/resetPassword').replace(
        queryParameters: {
          'mobileNumber': mobile,
          'username': username,
          'password': password,
        },
      );

  static String requestSummaryAccess(
          int requestingPromoter, int targetPromoter, String reason) =>
      "${baseUrl}api/request?promoterIdRequestingAccess=$requestingPromoter&targetPromoterId=$targetPromoter&reason=$reason";
  static String requestList(promoterId) =>
      "${baseUrl}api/my-requests?promoterId=$promoterId";
  static String markOpened(requestId) => "${baseUrl}api/mark-opened/$requestId";

  // pending approval promoter
  static String getPromoterByStatus(status) =>
      "${baseUrl}api/Promoters/getByStatus?status=$status";
  static String changePromoterStatus(status, id) =>
      "${baseUrl}api/saveStatus/$id/$status";
  static String deletePromoterById(id) => "${baseUrl}api/deletePromotersBy/$id";
}
