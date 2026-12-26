import 'package:flutter_test/flutter_test.dart';
import 'package:job_finder_app/features/applications/data/models/application_model.dart';
void main(){
 test('application retains PDF reference, status and salary',(){
 final a=ApplicationModel.fromJson({'jobId':5,'cvUrl':'ref','expectedSalary':12000,'status':'Pending'});
 expect(a.toJson()['cvUrl'],'ref');expect(a.status,'Pending');expect(a.expectedSalary,12000.0);
 });
}
