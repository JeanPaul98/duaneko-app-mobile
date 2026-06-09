import 'package:dio/dio.dart';
import 'package:duaneko_2/constants/constants.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../constants/endpoints.dart';

class StatistiquesScreen extends StatefulWidget {
  const StatistiquesScreen({super.key});

  @override
  State<StatistiquesScreen> createState() => _StatistiquesScreenState();
}

class _StatistiquesScreenState extends State<StatistiquesScreen> {
  List reports = [];
  List reportsUsers = [];
  List reportsStateUser = [];
  List reportsState = [];

  List users = [];
  bool isCircular = false;
  String token = '';
  SharedPreferences? sharedPreferences;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      sharedPreferences = await SharedPreferences.getInstance();
      token = sharedPreferences!.getString('access_token')!;

      getAllReportUser();
      getStateReportsUser();
      getStateReports();
    });

    getAllReport();
    // getAllUsers();
  }

  Future getAllReport() async {
    final dio = Dio();
    try {
      final res = await dio.get('${Endpoints.baseUrl}/auth/reports/all',
          options: Options(responseType: ResponseType.json, method: "GET"));
      // print(res.data);
      setState(() {
        reports = res.data['reports'] as List;
      });
    } on DioException catch (e) {
      print(e);
    }
    return null;
  }

  Future getAllReportUser() async {
    final dio = Dio();
    dio.options.headers["Authorization"] = "Bearer $token";
    try {
      var res = await dio.get('${Endpoints.baseUrl}/auth/reports',
          options: Options(responseType: ResponseType.json, method: "GET"));

      setState(() {
        reportsUsers = res.data['reports'] as List;
        print(reportsUsers);
      });
    } on DioException catch (e) {
      print(e);
    }
    return null;
  }

  Future getStateReportsUser() async {
    final dio = Dio();
    dio.options.headers["Authorization"] = "Bearer $token";
    try {
      var res = await dio.get('${Endpoints.baseUrl}/auth/reports/state',
          options: Options(responseType: ResponseType.json, method: "GET"));

      setState(() {
        reportsStateUser = res.data['reports'] as List;
      });
    } on DioException catch (e) {
      print(e);
    }
    return null;
  }

  Future getStateReports() async {
    final dio = Dio();

    try {
      var res = await dio.get('${Endpoints.baseUrl}/auth/reports/state/all',
          options: Options(responseType: ResponseType.json, method: "GET"));

      setState(() {
        reportsState = res.data['reports'] as List;
      });
    } on DioException catch (e) {
      print(e);
    }
    return null;
  }

  // Future getAllUsers() async {
  //   final dio = Dio();
  //   try {
  //     final resp = await dio.get('${Endpoints.baseUrl}/auth/users/all',
  //         options: Options(responseType: ResponseType.json, method: "GET"));
  //     // print(resp.data);
  //     setState(() {
  //       users = resp.data['users'] as List;
  //       // print(users);
  //     });
  //   } on DioError catch (e) {
  //     print(e);
  //   }
  //   return null;
  // }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
      appBar: AppBar(
        title: const Text('Statistiques'),
      ),
      body: Column(children: [
        SizedBox(
          height: 109,
          child: Card(
            elevation: 4,
            child: ListTile(
              leading: const Icon(
                Icons.report,
                color: kPrimaryColor,
              ),
              title: Container(
                margin: const EdgeInsets.only(top: 10),
                child: Text('Mes Signalements :',
                    style: GoogleFonts.roboto(
                        color: const Color(0xFF000000),
                        fontSize: 20,
                        fontWeight: FontWeight.w400)),
              ),
              subtitle: Text(reportsUsers.length.toString(),
                  style: GoogleFonts.roboto(
                      color: const Color(0xFF000000),
                      fontSize: 27,
                      fontWeight: FontWeight.w400)),
            ),
          ),
        ),
        const SizedBox(
          height: 5,
        ),
        SizedBox(
          height: 109,
          child: Card(
            elevation: 4,
            child: ListTile(
              leading: const Icon(
                Icons.check_circle,
                color: kPrimaryColor,
              ),
              title: Container(
                margin: const EdgeInsets.only(top: 10),
                child: Text('Mes Signalements Ramassés :',
                    style: GoogleFonts.roboto(
                        color: const Color(0xFF000000),
                        fontSize: 20,
                        fontWeight: FontWeight.w400)),
              ),
              subtitle: Text(reportsStateUser.length.toString(),
                  style: GoogleFonts.roboto(
                      color: const Color(0xFF000000),
                      fontSize: 27,
                      fontWeight: FontWeight.w400)),
            ),
          ),
        ),
        const SizedBox(
          height: 5,
        ),
        SizedBox(
          height: 109,
          child: Card(
            elevation: 4,
            child: ListTile(
              leading: const Icon(
                Icons.report,
                color: kPrimaryColor,
              ),
              title: Container(
                margin: const EdgeInsets.only(top: 10),
                child: Text('Signalements :',
                    style: GoogleFonts.roboto(
                        color: const Color(0xFF000000),
                        fontSize: 20,
                        fontWeight: FontWeight.w400)),
              ),
              subtitle: Text(reports.length.toString(),
                  style: GoogleFonts.roboto(
                      color: const Color(0xFF000000),
                      fontSize: 27,
                      fontWeight: FontWeight.w400)),
            ),
          ),
        ),
        const SizedBox(
          height: 5,
        ),
        SizedBox(
          height: 109,
          child: Card(
            elevation: 4,
            child: ListTile(
              leading: const Icon(
                Icons.check_circle,
                color: kPrimaryColor,
              ),
              title: Container(
                margin: const EdgeInsets.only(top: 10),
                child: Text('Ramassés :',
                    style: GoogleFonts.roboto(
                        color: const Color(0xFF000000),
                        fontSize: 20,
                        fontWeight: FontWeight.w400)),
              ),
              subtitle: Text(reportsState.length.toString(),
                  style: GoogleFonts.roboto(
                      color: const Color(0xFF000000),
                      fontSize: 27,
                      fontWeight: FontWeight.w400)),
            ),
          ),
        ),
      ]),
    ));
  }
}
