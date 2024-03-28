/**
 * Created by GVitanza on 16/10/2020.
 */

@IsTest
public class AggiornaFreschezzaControllerTest {
    @IsTest
    static void testBehavior() {
        Account acc = TestMethod_Data.createSimpleAccountInsertRequiredObjects();
        acc.Z_MacroCat__c = 'EU';
        insert acc;

        Casi__c casiCS = TestMethod_Data.createCasiCustomSetting();
        insert casiCS;

        Case tkt = TestMethod_Data.createCase();
        tkt.AccountId = acc.Id;
        insert tkt;

        AggiornaFreschezzaController.aggiorna(acc.Id);
        AggiornaFreschezzaController.aggiorna(tkt.Id);

    }
}