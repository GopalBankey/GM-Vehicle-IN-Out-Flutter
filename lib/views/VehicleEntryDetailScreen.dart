import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:numberplatefinder/customs/custom_app_bar.dart';
import 'package:numberplatefinder/models/entries_model.dart';
import 'package:numberplatefinder/utils/app_colors.dart';

class VehicleEntryDetailScreen extends StatelessWidget {
  final EntryData? entryData;

  VehicleEntryDetailScreen({super.key, required this.entryData});

  String formatDate(String? date) {
    if (date == null || date.isEmpty) return "--";
    return DateFormat("dd MMM yyyy, hh:mm a").format(DateTime.parse(date));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:CustomAppBar(title: "Vehicle Details",showBackButton: true,),
      // backgroundColor: Color(0xffF4F6FA),
      // appBar: AppBar(
      //   title: Text(
      //     "Vehicle Details",
      //     style: TextStyle(fontWeight: FontWeight.bold),
      //   ),
      //   backgroundColor: Colors.blueAccent,
      //   elevation: 0,
      // ),

      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [

            _headerCard(),

            SizedBox(height: 16),

            _infoCard(
              title: "Owner Information",
              icon: Icons.person,

              items: {
                "Owner Name": entryData?.ownerName ?? "--",
                "Driver Name":entryData?.driverName == null || entryData?.driverName == "" ? "--" : entryData?.driverName ?? "--",
                "Mobile Number": entryData?.mobile ?? "--",
                "Chassis Number": entryData?.chassisNumber ?? "--",
              },
            ),

            SizedBox(height: 16),

            _infoCard(
              title: "Entry Details",
              icon: Icons.info_outline,
              items: {
                "Has Key": (entryData?.key ?? false) ? "Yes" : "No",
                "In Time": formatDate(entryData?.inTime),
                "Out Time": formatDate(entryData?.outTime),
                "Note": entryData?.note ?? "--",

              },
            ),
            SizedBox(height: 16),

            _servicesCard(),

            SizedBox(height: 16),

            _imagesCard(),


            SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _servicesCard() {
    final services = entryData?.services ?? [];
    final otherService = entryData?.otherService;

    if (services.isEmpty &&
        (otherService == null || otherService.isEmpty)) {
      return SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.12),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.miscellaneous_services,
                  size: 26, color: AppColors.primary),
              SizedBox(width: 10),
              Text(
                "Services",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          //  NORMAL SERVICES
          ...services.map((service) => Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                const Icon(Icons.circle,
                    size: 8, color: Colors.black54),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    service.serviceName ?? "--",
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          )),

          //  OTHER SERVICE
          if (otherService != null && otherService.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  const Icon(Icons.circle,
                      size: 8, color: Colors.black54),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "$otherService (Other)",
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }


  // ================= Header Card ================
  Widget _headerCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color:AppColors.primary,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blueAccent.withOpacity(0.3),
            blurRadius: 10,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            entryData?.vehicleNumber ?? "N/A",
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 1.5,
            ),
          ),
          SizedBox(height: 6),
          Text(
            "Entry ID: ${entryData?.id}",
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  // ================= Info Card ================
  Widget _infoCard({
    required String title,
    required IconData icon,
    required Map<String, String> items,
  }) {
    return Container(
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.12),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            children: [
              Icon(icon, size: 26, color: AppColors.primary),
              SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          SizedBox(height: 12),

          ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: items.length,

            itemBuilder: (context, index) {
            return  Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 120,
                    child: Text(
                      items.keys.elementAt(index),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      items.values.elementAt(index),

                      style: TextStyle(color: Colors.black54),
                    ),
                  ),
                ],
              ),
            );
          },)


        ],
      ),
    );
  }

  // ================= Images Card ================
  Widget _imagesCard() {
    return Container(
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.12),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.image, size: 26, color: AppColors.primary),
              SizedBox(width: 10),
              Text(
                "Vehicle Images",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          SizedBox(height: 16),

          _imageTile(
            title: "RC Front Photo",
            url: entryData?.rcFrontPhoto,
          ),

          SizedBox(height: 16),
          _imageTile(
            title: "RC Back Photo",
            url: entryData?.rcBackPhoto,
          ),

          SizedBox(height: 16),

          _imageTile(
            title: "Vehicle Photo",
            url: entryData?.vehiclePhoto,
          ),

          SizedBox(height: 16),

          _imageTile(
            title: "ID Card Front Photo",
            url: entryData?.idCardFrontPhoto,
          ), SizedBox(height: 16),

          _imageTile(
            title: "ID Card Back Photo",
            url: entryData?.idCardBackPhoto,
          ),
        ],
      ),
    );
  }

  Widget _imageTile({required String title, required String? url}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 8),
        Container(
          height: 180,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: Colors.grey[200],
            border: Border.all(color: Colors.grey.shade300),
          ),
          clipBehavior: Clip.antiAlias,
          child: url == null || url.isEmpty
              ? Center(
            child: Text(
              "No Image",
              style: TextStyle(color: Colors.black45),
            ),
          )
              : Image.network(
            url,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Center(
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return Center(
                child: Text(
                  "Failed to Load",
                  style: TextStyle(color: Colors.red),
                ),
              );
            },
          ),
        )
      ],
    );
  }



}
