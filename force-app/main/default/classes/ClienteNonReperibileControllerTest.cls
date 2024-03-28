/**
 * Created by mmarinelli on 14/10/2020.
 */
@IsTest
public class ClienteNonReperibileControllerTest {
    @TestSetup
    static void generateData(){

        Casi__c casiCS = TestMethod_Data.createCasiCustomSetting();
        insert casiCS;
        Email__c emailCS = TestMethod_Data.createEmailCustomSetting();
        Case ticket = TestMethod_Data.createCase();
        List<Case> casiList = new List<Case>();

        ticket.Z_Caso_Oggetto__c = 'ZED FO Commerciale';
        ticket.Status = 'Da Assegnare';
        ticket.Origin = '800.837.035';
        casiList.add(ticket);


        insert casiList;

    }
    @IsTest
    static void test00(){
        Case c = [SELECT Id FROM Case LIMIT 1];
        ClienteNonReperibileController.getUserId();
        ClienteNonReperibileController.getCustomSetting();
        ClienteNonReperibileController.getCase(c.Id);
        ClienteNonReperibileController.saveCase(c.Id);
    }


}