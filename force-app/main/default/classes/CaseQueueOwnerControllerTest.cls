/**
 * Created by mmarinelli on 23/09/2020.
 */
@IsTest
public with sharing class
CaseQueueOwnerControllerTest {
    @IsTest
    public static void Test00(){
        /*CaseServizioCode__mdt csc = new CaseServizioCode__mdt();
        csc.DeveloperName='Test';
        csc.Label='Test';
        csc.Coda__c='Test';
        csc.Oggetto__c='Test';
        csc.Servizio__c='Test';
        insert csc;*/
        Group g = new Group();
        g.DeveloperName='Test';
        g.Name='ZED BO Admin MHWEB';
        g.Type='Queue';
        insert g;

        Test.startTest();
        CaseQueueOwnerController.getQueue('Problema Prodotto');
        Test.stopTest();
    }

}