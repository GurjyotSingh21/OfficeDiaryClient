import 'package:flutter/material.dart';
import 'package:oms/view/pages/Emp_User/apply_leave_screen.dart';

class EmpLeaveScreen extends StatefulWidget {
  const EmpLeaveScreen({super.key});

  @override
  State<EmpLeaveScreen> createState() => _EmpLeaveScreenState();
}

class _EmpLeaveScreenState extends State<EmpLeaveScreen>
    with SingleTickerProviderStateMixin {
  int availableLeave = 7;
  int leaveUsed = 2;
  int selectedTab = 0; // 0: Pending, 1: Approved, 2: Rejected

  List<Map<String, String>> pendingHistory = [
    {
      "date": "13 September 2025",
      "from": "15 Sept",
      "to": "17 Dec",
      "days": "2 Days",
    },
  ];

  List<Map<String, String>> approvedHistory = [
    {
      "date": "13 September 2025",
      "from": "18 Sept",
      "to": "20 Sept",
      "days": "3 Days",
      "status": "Approved at 19 Sept 2024",
      "by": "john",
    },
  ];

  List<Map<String, String>> rejectedHistory = [
    {
      "date": "13 September 2025",
      "from": "18 Sept",
      "to": "22 July",
      "days": "307 Days",
      "status": "Rejected at 19 Sept 2024",
      "by": "Jane",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          // Header Section
          Container(
            height: 190,
            color: Theme.of(context).colorScheme.primary, // Vivid purple
            padding: EdgeInsets.only(top: 40, bottom: 24, left: 16, right: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 60),
                    Text(
                      "Leave Summary",
                      style: TextStyle(
                        fontSize: 20,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      "Submit Leave",
                      style: TextStyle(fontSize: 14, color: Colors.white70),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ApplyLeaveScreen(),
                      ),
                    );
                  },

                  child: Icon(Icons.add, color: Colors.white, size: 28),
                ),
              ],
            ),
          ),
          // Total Leave Widget Section
          Padding(
            padding: EdgeInsets.symmetric(vertical: 18, horizontal: 16),
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Total Leave",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).textTheme.bodyLarge!.color,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "Period 1 Jan 2024 - 30 Dec 2024",
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).textTheme.bodyMedium!.color,
                      ),
                    ),
                    SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _leaveStatCard(
                            title: "Available",
                            value: availableLeave.toString(),
                            color: Colors.green,
                          ),
                        ),
                        SizedBox(width: 14),
                        Expanded(
                          child: _leaveStatCard(
                            title: "Leave Used",
                            value: leaveUsed.toString(),
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Tabs Section
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              children: [
                _tabButton(
                  "Pending",
                  0,
                  Colors.blue,
                  Icons.hourglass_top,
                  selectedTab == 0,
                ),
                _tabButton(
                  "Approved",
                  1,
                  Colors.green,
                  Icons.check_circle,
                  selectedTab == 1,
                ),
                _tabButton(
                  "Rejected",
                  2,
                  Colors.red,
                  Icons.cancel,
                  selectedTab == 2,
                ),
              ],
            ),
          ),
          SizedBox(height: 18),
          // Leave History Section
          Expanded(child: _buildLeaveHistory()),
        ],
      ),
    );
  }

  Widget _tabButton(
    String label,
    int index,
    Color color,
    IconData icon,
    bool selected,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedTab = index;
          });
        },
        child: Container(
          height: 38,
          margin: EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: selected ? color.withValues(alpha: 0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: selected ? color : Colors.grey),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (selected || index == 0 || index == 2)
                Icon(icon, size: 18, color: color),
              SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: selected
                      ? color
                      : Theme.of(context).textTheme.bodyMedium!.color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _leaveStatCard({
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.circle, size: 12, color: color),
          SizedBox(width: 6),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).textTheme.bodyLarge!.color,
                ),
              ),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(context).textTheme.bodyMedium!.color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLeaveHistory() {
    List<Map<String, String>> data;
    if (selectedTab == 0) {
      data = pendingHistory;
    } else if (selectedTab == 1) {
      data = approvedHistory;
    } else {
      data = rejectedHistory;
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16),
      itemCount: data.length,
      itemBuilder: (context, idx) {
        final item = data[idx];
        return Card(
          elevation: 1,
          margin: EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item["date"] ?? "",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).textTheme.bodyLarge!.color,
                  ),
                ),
                SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Leave Date",
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(
                                context,
                              ).textTheme.bodyMedium!.color,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            "${item['from']} - ${item['to']}",
                            style: TextStyle(
                              fontSize: 14,
                              color: Theme.of(
                                context,
                              ).textTheme.bodyLarge!.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            "Total Days",
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(
                                context,
                              ).textTheme.bodyMedium!.color,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            item["days"] ?? "",
                            style: TextStyle(
                              fontSize: 14,
                              color: Theme.of(
                                context,
                              ).textTheme.bodyLarge!.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                if (selectedTab == 1 && item.containsKey("status"))
                  Row(
                    children: [
                      Icon(Icons.check_circle, size: 16, color: Colors.green),
                      SizedBox(width: 6),
                      Text(
                        item["status"] ?? "",
                        style: TextStyle(color: Colors.green, fontSize: 13),
                      ),
                      Spacer(),
                      Text(
                        "By ${item["by"]}",
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyMedium!.color,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                if (selectedTab == 2 && item.containsKey("status"))
                  Row(
                    children: [
                      Icon(Icons.cancel, size: 16, color: Colors.red),
                      SizedBox(width: 6),
                      Text(
                        item["status"] ?? "",
                        style: TextStyle(color: Colors.red, fontSize: 13),
                      ),
                      Spacer(),
                      Text(
                        "By ${item["by"]}",
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyMedium!.color,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
