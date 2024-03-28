/**
 * Created by GVitanza on 15/10/2020.
 */

@IsTest
public class Caso_BI_BU_Controllo_CampiTest {

    static testMethod void Caso_BI_BU_Controllo_Campi()
    {
        // Inserisco un caso 'In Carico'
        Case tkt = new Case();
        Account acc = TestMethod_Data.createSimpleAccountInsertRequiredObjects();
        acc.Name = 'BTICINO SPA';
        acc.sede_invio_NC__c = true;
        acc.Z_Flag_SedeOmaggio__c = true;
        acc.sede_invio_extrasconto__c = true;
        acc.Z_MacroCat__c = 'IT';
        insert acc;
        WFCAFGUtilities.stop = false;
        Casi__c casiCost = TestMethod_Data.createCasiCustomSetting();
        casiCost.BloccaCambioTitolare__c = false;
        insert casiCost;
        tkt.Z_Utente_Finale_RagSoc__c = 'UtenteFinale_XXX';
        tkt.AccountId = acc.Id;
        tkt.Z_Caso_Servizio__c = 'Problema Prodotto';
        tkt.Z_Caso_Oggetto__c = 'ZED BO Prevendita';
        tkt.Status = 'In Carico';
        Boolean verifyCheck = TriggerUtilities.isDisableForUser();
        //Boolean verifyCheck1 = TriggerUtilities.isBypassTrigger;
        Boolean verifyCheck2 = TriggerUtilities.isDisableForUser();


        try {
            insert tkt;
        }catch(exception e) {}

        // Inserisco un caso 'Da Assegnare'
        try {
            Case tkt2 = new Case();
            tkt2.Status = 'Da Assegnare';
            tkt2.Z_Utente_Finale_RagSoc__c = 'UtenteFinale_XXX';
            tkt2.AccountId = acc.Id;
            tkt2.Z_Caso_Servizio__c = 'Problema Prodotto';
            tkt2.Z_Caso_Oggetto__c = 'Problema Installativo';
            insert tkt2;
        }catch(exception e) {}

        // Inserisco un caso con Cliente e Z_Utente_Finale_RagSoc__c nulli
        try {
            Case tkt3 = new Case();
            tkt3.Status = 'Da Assegnare';
            tkt3.Z_Utente_Finale_RagSoc__c = null;
            tkt3.AccountId = null;
            tkt3.Z_Caso_Servizio__c = 'Problema Prodotto';
            tkt3.Z_Caso_Oggetto__c = 'Problema Installativo';
            insert tkt3;
        }catch(exception e) {}

    }
}