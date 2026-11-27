import 'package:flutter/material.dart';

// class FilterScreen extends StatefulWidget {
//   @override
//   State<FilterScreen> createState() => _FilterScreenState();
// }
//
// class _FilterScreenState extends State<FilterScreen> {
//   // Interests dropdown
//
//   // Age slider
//   RangeValues ageRange = RangeValues(18, 35);
//
//   // Looking for
//   final List<String> lookingForOptions = ['Male', 'Female', 'Other'];
//   String? lookingFor;
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Filter")),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Text("Interests", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
//             // DropdownButtonFormField<String>(
//             //   value: selectedInterest,
//             //   items: interests
//             //       .map((i) => DropdownMenuItem(value: i, child: Text(i)))
//             //       .toList(),
//             //   onChanged: (value) => setState(() => selectedInterest = value),
//             //   decoration: InputDecoration(
//             //     border: OutlineInputBorder(),
//             //     contentPadding: EdgeInsets.symmetric(horizontal: 12),
//             //   ),
//             // ),
//             SizedBox(height: 20),
//
//             Text("Age Range", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
//             RangeSlider(
//               values: ageRange,
//               min: 18,
//               max: 60,
//               divisions: 42,
//               labels: RangeLabels(
//                 ageRange.start.round().toString(),
//                 ageRange.end.round().toString(),
//               ),
//               onChanged: (values) => setState(() => ageRange = values),
//             ),
//             SizedBox(height: 20),
//
//             Text("Looking for", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
//             DropdownButtonFormField<String>(
//               value: lookingFor,
//               items: lookingForOptions
//                   .map((i) => DropdownMenuItem(value: i, child: Text(i)))
//                   .toList(),
//               onChanged: (value) => setState(() => lookingFor = value),
//               decoration: InputDecoration(
//                 border: OutlineInputBorder(),
//                 contentPadding: EdgeInsets.symmetric(horizontal: 12),
//               ),
//             ),
//             SizedBox(height: 30),
//
//             Center(
//               child: ElevatedButton(
//                 onPressed: () {
//                   // Apply filters
//                   Navigator.pop(context, {
//
//                     'ageRange': ageRange,
//                     'lookingFor': lookingFor,
//                   });
//                 },
//                 child: Text("Apply Filters"),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';

class FilterScreen extends StatefulWidget {
  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {

  // AGE RANGE
  RangeValues ageRange = const RangeValues(18, 35);

  // LOOKING FOR
  final List<String> lookingForOptions = [
    'Male',
    'Female',
    'Other'
  ];

  String? lookingFor;
  bool onlineOnly = false;

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xFFFAF3E7),

      appBar: AppBar(
        elevation: 0,
        centerTitle: true,

        backgroundColor: Colors.white,
        foregroundColor: Colors.black,

        title: const Text(
          "Filters",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
      ),

      body: SingleChildScrollView(

        padding: const EdgeInsets.all(18),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            // ================= HEADING =================

            const Text(
              "Find Your Perfect Match",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF5A0016),
              ),
            ),

            const SizedBox(height: 8),

            Text(
              "Adjust filters to discover better profiles",
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 15,
              ),
            ),

            const SizedBox(height: 30),

            // ================= AGE RANGE CARD =================

            Container(

              padding: const EdgeInsets.all(18),

              decoration: BoxDecoration(
                color: Colors.white,

                borderRadius: BorderRadius.circular(20),

                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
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

                      Icon(
                        Icons.cake_outlined,
                        color: Color(0xFF800020),
                      ),

                      SizedBox(width: 10),

                      Text(
                        "Age Range",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Center(
                    child: Text(
                      "${ageRange.start.round()} - ${ageRange.end.round()} Years",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF5A0016),
                      ),
                    ),
                  ),

                  RangeSlider(

                    values: ageRange,

                    min: 18,
                    max: 60,

                    divisions: 42,

                    activeColor: const Color(0xFF800020),

                    inactiveColor: Color(0xFFF1E4CF),

                    labels: RangeLabels(
                      ageRange.start.round().toString(),
                      ageRange.end.round().toString(),
                    ),

                    onChanged: (values) {

                      setState(() {
                        ageRange = values;
                      });
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ================= LOOKING FOR CARD =================

            Container(

              padding: const EdgeInsets.all(18),

              decoration: BoxDecoration(
                color: Colors.white,

                borderRadius: BorderRadius.circular(20),

                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [

                  // ================= TITLE =================

                  Row(
                    children: const [

                      Icon(
                        Icons.favorite_border,
                        color: Color(0xFF800020),
                      ),

                      SizedBox(width: 10),

                      Text(
                        "Looking For",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // ================= DROPDOWN =================

                  DropdownButtonFormField<String>(

                    value: lookingFor,

                    borderRadius: BorderRadius.circular(14),

                    decoration: InputDecoration(

                      filled: true,
                      fillColor: const Color(0xFFFAF3E7),

                      hintText: "Select gender",

                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),

                      enabledBorder: OutlineInputBorder(

                        borderRadius: BorderRadius.circular(16),

                        borderSide: BorderSide(
                          color: Color(0xFFF1E4CF),
                        ),
                      ),

                      focusedBorder: OutlineInputBorder(

                        borderRadius: BorderRadius.circular(16),

                        borderSide: const BorderSide(
                          color: Color(0xFF800020),
                          width: 2,
                        ),
                      ),
                    ),

                    items: lookingForOptions.map((item) {

                      return DropdownMenuItem(
                        value: item,
                        child: Text(item),
                      );

                    }).toList(),

                    onChanged: (value) {

                      setState(() {
                        lookingFor = value;
                      });
                    },
                  ),

                  const SizedBox(height: 24),

                  // ================= ONLINE USERS =================

                  Container(

                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),

                    decoration: BoxDecoration(

                      color: const Color(0xFFFAF3E7),

                      borderRadius: BorderRadius.circular(16),

                      border: Border.all(
                        color: Color(0xFFF1E4CF),
                      ),
                    ),

                    child: Row(
                      children: [

                        const Icon(
                          Icons.circle,
                          color: Colors.green,
                          size: 16,
                        ),

                        const SizedBox(width: 12),

                        const Expanded(
                          child: Text(
                            "Show Online Users Only",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),

                        Switch(

                          value: onlineOnly,

                          activeColor: const Color(0xFF800020),

                          onChanged: (value) {

                            setState(() {
                              onlineOnly = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // ================= APPLY BUTTON =================

            SizedBox(

              width: double.infinity,
              height: 58,

              child: ElevatedButton(

                style: ElevatedButton.styleFrom(

                  backgroundColor: const Color(0xFF800020),

                  elevation: 0,

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),

                onPressed: () {

                  Navigator.pop(context, {

                    'ageRange': ageRange,
                    'lookingFor': lookingFor,
                    'onlineOnly': onlineOnly,
                  });
                },

                child: const Text(

                  "Apply Filters",

                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}