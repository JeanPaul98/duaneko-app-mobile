import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../constants/endpoints.dart';
import 'detail_actu_screen.dart';

class ActuScreen extends StatefulWidget {
  const ActuScreen({super.key});

  @override
  State<ActuScreen> createState() => _ActuScreenState();
}

class _ActuScreenState extends State<ActuScreen> {
  // ignore: prefer_typing_uninitialized_variables
  var reports;
  String token = '';
  SharedPreferences? sharedPreferences;

  Future getAllReport() async {
    final dio = Dio();
    dio.options.headers["Authorization"] = "Bearer $token";
    try {
      var res = await dio.get('${Endpoints.baseUrl}/auth/reports/all',
          options: Options(
            responseType: ResponseType.json,
            method: "GET",
          ));

      setState(() {
        reports = res.data['reports'] as List;
        print(reports);
      });
    } on DioException catch (e) {
      print(e);
    }
    return null;
  }

  void getUserConnect() async {
    final dio = Dio();

    dio.options.headers["Authorization"] = "Bearer $token";
    try {
      Response response = await dio.get(
        "${Endpoints.baseUrl}/auth/me",
      );
      print(response.statusCode);
    } on DioException catch (e) {
      print('Erreur:${e.response!.data}');
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      sharedPreferences = await SharedPreferences.getInstance();
      token = sharedPreferences!.getString('access_token')!;

      getUserConnect();
      getAllReport();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
            appBar: AppBar(
              leading: Container(),
              title: const Text('Actualite'),
            ),
            body: reports == null
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: reports == null ? 0 : reports.length,
                    itemBuilder: (context, index) {
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.white,
                            radius: 40,
                            child: CachedNetworkImage(
                              imageUrl:
                                  "${Endpoints.baseUrl}/image/${reports[index]['image']}",
                            ),
                          ),
                          title: Text(reports[index]['type']),
                          subtitle: Text(reports[index]['status']),
                          trailing: const Icon(Icons.navigate_next),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      DetailActuScreen(report: reports[index])),
                            );
                          },
                        ),
                      );
                    },
                  )));
  }
}
