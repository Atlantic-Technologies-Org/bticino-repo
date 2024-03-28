/**
 * Created by GVitanza on 16/10/2020.
 */

@IsTest
public class Solleciti_AITest {

    static testMethod void Solleciti_AI()
    {
        //10/07/2012:Aborsani: aggiornato metodo di test

        //Creo un cliente
        Account acc = TestMethod_Data.createSimpleAccountInsertRequiredObjects();
        acc.sede_invio_NC__c = true;
        acc.Z_Flag_SedeOmaggio__c = true;
        acc.sede_invio_extrasconto__c = true;
        acc.Z_MacroCat__c = 'EU';
        insert acc;
        WFCAFGUtilities.stop = false;

        Casi__c casiCS = TestMethod_Data.createCasiCustomSetting();
        insert casiCS;

        //Creo un tkt
        Case tkt = TestMethod_Data.createCase();
        tkt.AccountId = acc.Id;
        insert tkt;

        //Genero diversi solleciti
        List<Z_Sollecito__c> listSoll = new List<Z_Sollecito__c>();

        Z_Sollecito__c soll;
        for(integer i=0;i<2;i++){
            soll = new Z_Sollecito__c(Z_Id_Caso__c= tkt.Id,
                    Testo_Sollecito__c = 'TESTO SOLLECITO');

            listSoll.add(soll);
        }

        WFCAFGUtilities.stop = false;

        insert listSoll;


    }
}