/**
 * Created by Gabriele Vitanza on 21/12/2020.
 */

@IsTest
private class InoltroFrontOfficeControllerTest {
    @TestSetup
    static void initialize() {
        User us = new User(Id = UserInfo.getUserId());

       /* System.runAs(us) {
            //Creo una coda
            Group grpQueue = new Group(Name = 'myQueue', DeveloperName = 'myQueue', type = 'Queue');
            insert grpQueue;

            //Aggiungo user alla coda
            GroupMember member = new GroupMember();
            member.UserOrGroupId = UserInfo.getUserId();
            member.GroupId = grpQueue.Id;
            insert member;

            QueueSobject queueSObject = new QueueSobject(QueueId = grpQueue.Id, SobjectType = SObjectType.Case.getName());
            insert queueSObject;
        } */

/*
        List<Group> grpQueue = [SELECT Id FROM Group];
        List<GroupMember> grpMember = [SELECT Id, UserOrGroupId FROM GroupMember];

        System.debug('grpMember - grpQueue:: ' + grpMember.size() + ' - ' + grpQueue.size());
*/

        Case tkt = TestMethod_Data.createCase();
        insert tkt;
    }

    @IsTest
    static void testBehavior(){
        Case tkt = [SELECT Id FROM Case LIMIT 1];
        
        Group g = [SELECT Id FROM Group WHERE DeveloperName like '%front%' LIMIT 1];
        
        Profile p = [SELECT Id FROM Profile WHERE Name='System Administrator' or Name = 'Amministratore del sistema' LIMIT 1]; 
        User u = new User(Alias = 'standt', Email='standarduser123@testorg.com', 
            EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US', 
            LocaleSidKey='en_US', ProfileId = p.Id, 
            TimeZoneSidKey='America/Los_Angeles', UserName='standarduse123@testorg.com');

        System.runAs(u) {
            GroupMember member = new GroupMember();
            member.UserOrGroupId = u.Id;
            member.GroupId = g.Id;
            insert member;
            
            InoltroFrontOfficeController.clonaRecordApex(tkt.Id, g.Id, 'test', true);
        }
        
        

        InoltroFrontOfficeController.getQueue('My Home', 'Videocitofonia');

        InoltroFrontOfficeController.getUserId();
        InoltroFrontOfficeController.getCase(tkt.Id);
        
    }
}