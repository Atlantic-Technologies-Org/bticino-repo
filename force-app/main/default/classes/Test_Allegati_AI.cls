@IsTest
public class Test_Allegati_AI {

    @IsTest
    public static void testMethodAllegati(){
        
        Account acc = TestMethod_Data.createSimpleAccountInsertRequiredObjects();
        acc.Name = 'BTICINO SPA';
        acc.sede_invio_NC__c = true;
        acc.Z_Flag_SedeOmaggio__c = true;
        acc.sede_invio_extrasconto__c = true;
        acc.Z_MacroCat__c = 'IT';
        insert acc;
        
        Case tkt = new Case();
        tkt.Z_Utente_Finale_RagSoc__c = 'Rag_Soc';
        tkt.AccountId = acc.Id;
        tkt.Z_Caso_Servizio__c = 'Problema Prodotto';
        tkt.Z_Caso_Oggetto__c = 'Cliente non reperibile';
        tkt.Status = 'Da Assegnare';
        tkt.Z_Caso_Famiglia__c = 'CIVILE';
        tkt.Z_Caso_Sistema__c = 'RTA';
        tkt.Documentazione__c = 'AD-ITCM17DFG;AD-ITAIR/17C';
        insert tkt;

        Attachment a = new Attachment();
        a.Body = Blob.valueOf('test');
        a.Name = 'yyy';
        a.ParentId = tkt.Id;
        insert a;
    }
}