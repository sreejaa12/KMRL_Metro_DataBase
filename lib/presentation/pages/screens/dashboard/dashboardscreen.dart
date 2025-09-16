import 'package:flutter/material.dart';
import 'package:kmrldb/presentation/pages/screens/dashboard/directivesscreen.dart';
import 'package:kmrldb/presentation/widgets/appbar.dart';


class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(

      backgroundColor: Colors.grey[100],
      appBar: AppbarCustom(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              
              SizedBox(height: 20),

              // Welcome Card
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Welcome, Employee",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          "Your Knowledge Hub Dashboard",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    CircleAvatar(
                      radius: 24,
                      backgroundImage: AssetImage(
                        "assets/images/kochimetro.jpg",
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20),

              // Row(
              //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //   children: [
              //     _buildStatCard(
              //       "Awaiting Review",
              //       "5",
              //       Colors.red[100]!,
              //       Icons.hourglass_bottom,
              //       Colors.red,
              //     ),
              //     _buildStatCard(
              //       "Approved",
              //       "23",
              //       Colors.green[100]!,
              //       Icons.check_circle,
              //       Colors.green,
              //     ),
              //   ],
              // ),

              // Row(
              //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //   children: [
              //     _buildStatCard(
              //       "New Directives",
              //       "12",
              //       Colors.blue[100]!,
              //       Icons.task_alt,
              //       Colors.blue,
              //     ),
              //     _buildStatCard(
              //       "Action Required",
              //       "8",
              //       Colors.yellow[100]!,
              //       Icons.assignment,
              //       Colors.orange,
              //     ),
              //   ],
              // ),
              Row(
                
                children: [
                  _buildStatCard(
                    "Awaiting Review",
                    "5",
                    Icons.hourglass_bottom,
                    Colors.red,
                    Colors.red[100]!,
                  ),
                 
                  _buildStatCard(
                    "Approved",
                    "23",
                    Icons.check_circle,
                    Colors.green,
                    Colors.green[100]!,
                    
                  ),
                  
                ],
              ),
              SizedBox(height:8),
              GestureDetector(
                onTap: () {
                  // Navigate to another screen
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const Directivesscreen()));
                },
                child: Row(
                  
                  children: [
                    GestureDetector(
                      onTap: (){
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const Directivesscreen()));
                      },
                      child: _buildStatCard(
                        "New Directives",
                        "12",
                        Icons.task_alt,
                        Colors.blue,
                        Colors.blue[100]!,
                      ),
                    ),
                   
                    _buildStatCard(
                      "Action Required",
                      "8",
                      Icons.pending_actions_outlined,
                      const Color.fromARGB(255, 210, 198, 91),
                      Colors.yellow[100]!,
                      
                    ),
                    
                  ],
                ),
              ),
                SizedBox(height: 20),
              // Priority Documents
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Priority Documents",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "View All",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),

              _buildDocumentCard(
                "New Compliance Directive",
                "Action required by 30 Oct 2023",
                "High",
                Colors.red[100]!,
                Colors.red,
              ),
              _buildDocumentCard(
                "Safety Protocol Revisions",
                "Published on 20 Oct 2023",
                "Med",
                Colors.yellow[100]!,
                Colors.orange,
              ),
              _buildDocumentCard(
                "Updated Metro Timetable",
                "Effective: 25 Oct 2023",
                "Low",
                Colors.blue[100]!,
                Colors.blue,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String count,
   
    IconData icon,
    Color iconColor,
    Color iconBgColor,
  ) {
    //we have to pass the data that is fetched from the backend to this widget.
    //This data comes from the sender documents screen.
    return GestureDetector(
      onTap: () {
        // Navigator.push(context, MaterialPageRoute(builder: (context) => const ReviewerDocumentscreen()));
      },
      child: SizedBox(
        height: 150,
        width: 180,
      
        child: Card(
          color:const Color.fromARGB(255, 255, 255, 255),
              child:Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Column(
                 // mainAxisAlignment: MainAxisAlignment.start,
                 crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height:20,),
                  Container(
                    decoration: BoxDecoration(
                      color: iconBgColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(icon,color: iconColor,size:30,)),
                  SizedBox(height: 10,),  
                    Text(count,style: TextStyle(fontSize: 24,fontWeight: FontWeight.bold),),
                    SizedBox(height: 10,),
                    Text(title,style: TextStyle(fontSize: 14,color: Colors.grey[600]),textAlign: TextAlign.center,),
                ],),
              ),
        ),
      ),
    );
  }

  Widget _buildDocumentCard(
    String title,
    String subtitle,
    String priority,
    Color bgColor,
    Color priorityColor,
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.description, color: priorityColor),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: priorityColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              priority,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: priorityColor,
              ),
            ),
          ),
          SizedBox(width: 8),
          Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }
}
