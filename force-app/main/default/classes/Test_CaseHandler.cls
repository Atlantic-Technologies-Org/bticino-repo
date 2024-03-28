/**
*   Author:         Federica Trapani
*   Company:        Atlantic Technologies S.P.A. - www.atlantic-technologies.com
*   Creation Date:  26/07/2019
*   Description:    classe di test per il trigger Case (Caso.Trigger / CaseHandler.cls)
*                   far girare anche Test_ContentVersion per assicurare copertura di CaseHandler
*
**/
@isTest
public class Test_CaseHandler {




    static testMethod void Test_startManualAssignmentRule(){
        Test.startTest();
        Product2 prd = [SELECT Id FROM Product2 LIMIT 1];
        List<Case> casi = [Select id, Z_Caso_Oggetto__c, AssegnaConRegole__c From Case order by caseNumber desc];

        casi[0].Z_Caso_Oggetto__c = 'Gestione Contratti';
        casi[0].AssegnaConRegole__c = true;
        casi[0].Macrofamiglia__c = prd.Id;

        update casi[0];
        Test.stopTest();
    }

    @testSetup
	static void generateData(){

        Id pricebookId = Test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c();
        cs.StandardPricebookID__c=pricebookId;
        insert cs;

        Casi__c casiCS = TestMethod_Data.createCasiCustomSetting();
        insert casiCS;
        Case ticket = TestMethod_Data.createCase();
        List<Case> casiList = new List<Case>();

        ticket.Z_Caso_Oggetto__c = 'ZED FO Commerciale';
        ticket.Status = 'Da Assegnare';
        ticket.Origin = '800.837.035';
        casiList.add(ticket);


        insert casiList;

        Product2 macrofamiglia = new Product2();
        macrofamiglia.Name = 'My Macrofamiglia';
        macrofamiglia.ProductCode = 'CIV.';
        macrofamiglia.IsActive = true;
        macrofamiglia.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        insert macrofamiglia;

        Pricebook2 newprice = new Pricebook2();
        newprice.Name = Cost.LISTINO_RR+'%';
        newprice.IsActive = true;
        insert newprice;

        PricebookEntry pbEntry = new PricebookEntry(
                Pricebook2Id = newprice.Id,
                Product2Id = macrofamiglia.Id,
                UnitPrice = 100.00,
                IsActive = true
        );
        insert pbEntry;

        Group testGroup = new Group(Name='test group', Type='Queue');
        insert testGroup;

        System.runAs(new User(Id=UserInfo.getUserId()))
        {
            QueuesObject testQueue = new QueueSObject(QueueID = testGroup.id, SObjectType = 'Case');
            insert testQueue;
        }

        for(Case c : casiList){
            c.OwnerId = testGroup.Id;
        }

        update casiList;

        for(Case c : casiList){
            c.Z_Caso_Oggetto__c = 'Follow up';
            c.OwnerId = UserInfo.getUserId();
        }

        update casiList;

    }
}