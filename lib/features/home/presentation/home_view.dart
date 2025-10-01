import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import 'package:weather_app1/features/home/data/controller/controller.dart';

import 'package:weather_app1/features/home/data/models/currentWeatherModel.dart';
import 'package:weather_app1/features/home/data/models/fiveDaysWeatherModel.dart';

import '../../../core/http_services/http_services.dart';
import 'city_drop_down.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final TextEditingController searchController = TextEditingController();
  String city = 'Cairo';

  @override
  Widget build(BuildContext context) {
    DateTime now = DateTime.now();
    String month = DateFormat('MMMM').format(now);
    int year = now.year;
    String time = DateFormat('hh:mm a').format(now);

    return Scaffold(
        extendBody: true,
        body: SafeArea(
          child: Container(
            height: double.maxFinite,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/background.jpg"),
                fit: BoxFit.cover,
              ),
            ),
            child: FutureBuilder<WeatherData>(
              future: fetchWeatherData(city),
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return Container(
                    // Gradient overlay
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withOpacity(0.4),
                          Colors.black.withOpacity(0.2),
                          Colors.transparent,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: 16.w, vertical: 20.h),
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // 🔍 Search Box
                            GestureDetector(
                              onTap: () async {
                                final selected = await showModalBottomSheet<String>(
                                  context: context,
                                  backgroundColor: Colors.black.withOpacity(0.5),
                                  shape:  RoundedRectangleBorder(
                                    borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
                                  ),
                                  builder: (context) {
                                    return ListView(
                                      children: egyptCities.map((cityName) {
                                        return ListTile(
                                          title: Text(
                                            cityName,
                                            style: const TextStyle(color: Colors.white),
                                          ),
                                          onTap: () => Navigator.pop(context, cityName),
                                        );
                                      }).toList(),
                                    );
                                  },
                                );

                                if (selected != null) {
                                  setState(() {
                                    city = selected;
                                  });
                                }
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      city,
                                      style: const TextStyle(color: Colors.white, fontSize: 16),
                                    ),
                                    const Icon(Icons.arrow_drop_down, color: Colors.white),
                                  ],
                                ),
                              ),
                            )



                            ,SizedBox(height: 40.h),

                            // 🌤 Current Weather Card
                            Container(
                              padding: EdgeInsets.all(16.w),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20.r),
                                border: Border.all(
                                    color: Colors.white.withOpacity(0.3)),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  Text("$month, $year",
                                      style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 16.sp)),
                                  Text(time,
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 18.sp)),
                                  SizedBox(height: 2.h),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        snapshot.data!.currentWeather.name,
                                        style: TextStyle(
                                            fontSize: 28.sp,
                                            color: Colors.white),
                                      ),
                                      Text(
                                        " - ${snapshot.data!.currentWeather.country}",
                                        style: TextStyle(
                                            fontSize: 20.sp,
                                            color: Colors.white70),
                                      ),
                                    ],
                                  ),
                                  Divider(
                                      color: Colors.white30,
                                      thickness: 1,
                                      height: 20.h),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Column(
                                        children: [
                                          Text(
                                            '${(snapshot.data!.currentWeather.temp - 273.15).round()}°C',
                                            style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 40.sp,
                                                fontWeight: FontWeight.bold),
                                          ),
                                          SizedBox(height: 4),
                                          Text(
                                            'Max: ${(snapshot.data!.currentWeather.temp_max - 273.15).round()}°C | Min: ${(snapshot.data!.currentWeather.temp_min - 273.15).round()}°C',
                                            style: TextStyle(
                                                color: Colors.white70,
                                                fontSize: 14.sp),
                                          ),
                                        ],
                                      ),
                                      SizedBox(width: 50.w),
                                      Column(
                                        children: [
                                          Image.network(
                                            'https://openweathermap.org/img/wn/${snapshot.data!.currentWeather.icon}@2x.png',
                                            scale: 1.1,
                                          ),
                                          Text(
                                            snapshot.data!.currentWeather
                                                .description,
                                            style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 14.sp),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: 20.h),

                            // ⏰ Hourly Forecast
                            Row(
                              children: [
                                Icon(Icons.watch_later_outlined,
                                    color: Colors.white, size: 28.sp),
                                SizedBox(width: 8.w),
                                Text("Hourly Forecast",
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 22.sp,
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),

                            SizedBox(height: 16.h),

                            SizedBox(
                              height: 190.h,
                              child: ListView.separated(
                                physics: const BouncingScrollPhysics(),
                                scrollDirection: Axis.horizontal,
                                itemCount:
                                    snapshot.data!.fiveDaysWeather.list.length,
                                separatorBuilder: (context, index) =>
                                    SizedBox(width: 12.w),
                                itemBuilder: (context, index) {
                                  final forecast = snapshot
                                      .data!.fiveDaysWeather.list[index];
                                  return Container(
                                    width: 120.w,
                                    padding: EdgeInsets.all(12.w),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(15.r),
                                      border: Border.all(
                                          color: Colors.white.withOpacity(0.3)),
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          DateFormat('hh:mm a').format(
                                              DateTime.parse(forecast.dt_txt)),
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 14.sp),
                                        ),
                                        SizedBox(height: 8.h),
                                        Image.network(
                                          'https://openweathermap.org/img/wn/${forecast.weather[0].icon}@2x.png',
                                          scale: 1.5,
                                        ),
                                        Text(
                                          '${(forecast.temp - 273.15).round()}°C',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          forecast.weather[0].description,
                                          style: TextStyle(
                                              color: Colors.white70,
                                              fontSize: 12.sp),
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),

                            SizedBox(height: 20.h),

                            // 📅 Five Days Forecast
                            Row(
                              children: [
                                Icon(Icons.calendar_today,
                                    color: Colors.white, size: 24.sp),
                                SizedBox(width: 8.w),
                                Text(
                                  "5-Day Forecast",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 22.sp,
                                      fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),

                            SizedBox(height: 16.h),

                            SizedBox(
                              height: 200.h,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                physics: const BouncingScrollPhysics(),
                                itemCount:
                                    _getFiveDays(snapshot.data!.fiveDaysWeather)
                                        .length,
                                separatorBuilder: (context, index) =>
                                    SizedBox(width: 12.w),
                                itemBuilder: (context, index) {
                                  final forecast = _getFiveDays(
                                      snapshot.data!.fiveDaysWeather)[index];
                                  return Container(
                                    width: 120.w,
                                    padding: EdgeInsets.all(12.w),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(15.r),
                                      border: Border.all(
                                          color: Colors.white.withOpacity(0.3)),
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          DateFormat('EEE')
                                              .format(forecast['date']),
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 16.sp,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        SizedBox(height: 4.h),
                                        Image.network(
                                          'https://openweathermap.org/img/wn/${forecast['icon']}@2x.png',
                                          scale: 1.5,
                                        ),
                                        Text(
                                          'Max: ${forecast['max']}°C',
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        Text(
                                          'Min: ${forecast['min']}°C',
                                          style: TextStyle(
                                            color: Colors.white70,
                                            fontSize: 12.sp,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                } else if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.all(20.w),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error_outline,
                              color: Colors.redAccent, size: 60.sp),
                          SizedBox(height: 12.h),
                          Text(
                            "Something went wrong!",
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(
                            height: 12.h,
                          ),
                          ElevatedButton.icon(
                            onPressed: () {
                              setState(() {
                                city = 'cairo';
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.redAccent,
                              padding: EdgeInsets.symmetric(
                                  horizontal: 20.w, vertical: 12.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                            ),
                            icon:
                                const Icon(Icons.refresh, color: Colors.white),
                            label: Text("Retry",
                                style: TextStyle(
                                    color: Colors.white, fontSize: 16.sp)),
                          ),
                        ],
                      ),
                    ),
                  );
                } else {
                  return Shimmer.fromColors(
                    baseColor: Colors.grey[300]!,
                    highlightColor: Colors.grey[100]!,
                    child: Container(
                      // Gradient overlay
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.black.withOpacity(0.4),
                            Colors.black.withOpacity(0.2),
                            Colors.transparent,
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 20.h),
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // 🔍 Search Box
                              TextField(
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: Colors.white.withOpacity(0.2),
                                  hintStyle: TextStyle(
                                      color: Colors.white70, fontSize: 14.sp),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(18.r),
                                    borderSide: BorderSide.none,
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(18.r),
                                    borderSide:
                                        const BorderSide(color: Colors.white),
                                  ),
                                ),
                                style: TextStyle(
                                    color: Colors.white, fontSize: 16.sp),
                              ),

                              SizedBox(height: 40.h),

                              // 🌤 Current Weather Card
                              Container(
                                padding: EdgeInsets.all(16.w),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(20.r),
                                  border: Border.all(
                                      color: Colors.white.withOpacity(0.3)),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                              ),

                              SizedBox(height: 40.h),

                              // ⏰ Hourly Forecast
                              Row(
                                children: [
                                  Icon(Icons.watch_later_outlined,
                                      color: Colors.white, size: 28.sp),
                                  SizedBox(width: 8.w),
                                  Text("Hourly Forecast",
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 22.sp,
                                          fontWeight: FontWeight.w600)),
                                ],
                              ),

                              SizedBox(height: 16.h),

                              SizedBox(
                                height: 190.h,
                                child: ListView.separated(
                                  physics: const BouncingScrollPhysics(),
                                  scrollDirection: Axis.horizontal,
                                  itemCount: 5,
                                  separatorBuilder: (context, index) =>
                                      SizedBox(width: 12.w),
                                  itemBuilder: (context, index) {
                                    return Container(
                                      width: 120.w,
                                      padding: EdgeInsets.all(12.w),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.2),
                                        borderRadius:
                                            BorderRadius.circular(15.r),
                                        border: Border.all(
                                            color:
                                                Colors.white.withOpacity(0.3)),
                                      ),
                                    );
                                  },
                                ),
                              ),

                              SizedBox(height: 30.h),

                              // 📅 Five Days Forecast
                              Row(
                                children: [
                                  Icon(Icons.calendar_today,
                                      color: Colors.white, size: 24.sp),
                                  SizedBox(width: 8.w),
                                  Text(
                                    "5-Day Forecast",
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 22.sp,
                                        fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),

                              SizedBox(height: 16.h),

                              SizedBox(
                                height: 200.h,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  physics: const BouncingScrollPhysics(),
                                  itemCount: 5,
                                  separatorBuilder: (context, index) =>
                                      SizedBox(width: 12.w),
                                  itemBuilder: (context, index) {
                                    return Container(
                                      width: 120.w,
                                      padding: EdgeInsets.all(12.w),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.2),
                                        borderRadius:
                                            BorderRadius.circular(15.r),
                                        border: Border.all(
                                            color:
                                                Colors.white.withOpacity(0.3)),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }
              },
            ),
          ),
        ));
  }
}

// 🔹 دالة لتجميع بيانات الأيام
List<Map<String, dynamic>> _getFiveDays(FiveDaysWeatherModel model) {
  Map<String, Map<String, dynamic>> daily = {};

  for (var item in model.list) {
    DateTime date = DateTime.parse(item.dt_txt);
    String day = DateFormat('yyyy-MM-dd').format(date);

    double tempC = item.temp - 273.15;

    if (!daily.containsKey(day)) {
      daily[day] = {
        'date': date,
        'max': tempC,
        'min': tempC,
        'icon': item.weather[0].icon,
      };
    } else {
      // تحديث max/min
      daily[day]!['max'] =
          tempC > daily[day]!['max'] ? tempC : daily[day]!['max'];
      daily[day]!['min'] =
          tempC < daily[day]!['min'] ? tempC : daily[day]!['min'];
    }
  }

  // نخليها بس أول 5 أيام
  return daily.values.take(5).map((day) {
    return {
      'date': day['date'],
      'max': (day['max'] as double).round(),
      'min': (day['min'] as double).round(),
      'icon': day['icon'],
    };
  }).toList();
}

Future<CurrentWeather> getCurrentWeather({required String city}) async {
  var data = await HttpServices.getCurrentWeather(city: city);
  CurrentWeather weather = CurrentWeather.fromJson(data);
  return weather;
}

Future<FiveDaysWeatherModel> getFiveDaysWeather({required String city}) async {
  var data = await HttpServices.getFiveDaysWeather(city: city);
  FiveDaysWeatherModel weather = FiveDaysWeatherModel.fromJson(data);
  return weather;
}
