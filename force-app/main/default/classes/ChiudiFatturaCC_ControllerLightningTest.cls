/**
 * Created by mmarinelli on 10/09/2020.
 */
@IsTest
public class ChiudiFatturaCC_ControllerLightningTest {
    static testMethod void Test00(){
        Z_FatturaCC__c fattura = new Z_FatturaCC__c();
        fattura.Name='Test';
        fattura.Z_Anno__c='2030';
        fattura.Z_CodicePeriodo__c='';
        fattura.Z_Mese__c='12';
        fattura.Z_NumOrdine__c='0000';
        fattura.Z_Stato__c='Aperto';
        insert fattura;

        Test.startTest();



        ChiudiFatturaCC_ControllerLightning.getFatturaCC(fattura.Id);
        ChiudiFatturaCC_ControllerLightning.chiudiFattura(fattura.Id);

        Test.stopTest();
    }
}