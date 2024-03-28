/**
 * Created by GVitanza on 15/10/2020.
 */

@IsTest
public class ClonaCasoTest {
    static testMethod void ClonaCaso_Test()
    {
        Case tkt = new Case();
        Account acc = TestMethod_Data.createSimpleAccountInsertRequiredObjects();
        acc.Name = 'BTICINO SPA';
        acc.sede_invio_NC__c = true;
        acc.Z_Flag_SedeOmaggio__c = true;
        acc.sede_invio_extrasconto__c = true;
        acc.Z_MacroCat__c = 'IT';
        insert acc;
        tkt.Z_Utente_Finale_RagSoc__c = 'Rag_Soc';
        tkt.AccountId = acc.Id;
        tkt.Z_Caso_Servizio__c = 'Problema Prodotto';
        tkt.Z_Caso_Oggetto__c = 'Cliente non reperibile';
        tkt.Status = 'Da Assegnare';
        tkt.Z_Caso_Famiglia__c = 'CIVILE';
        tkt.Z_Caso_Sistema__c = 'RTA';
        tkt.Documentazione__c = 'AD-ITCM17DFG;AD-ITAIR/17C';
        try {
            insert tkt;
        }catch(exception e) {}

        Case tktClone = tkt.clone();

        ApexPages.currentPage().getParameters().put('id', tkt.Id);
        ClonaCaso that = new ClonaCaso(new ApexPages.StandardController(tkt));
        that.clonazione();
        that.backCaso();
        ClonaCaso.aggiuntaDocumentazioneTecncicaTkt(tkt, tktClone);
        ClonaCaso.updateCase(tkt.Id, 'AD-ITAIR/17C');
        Case testCase = ClonaCaso.getRecord(tkt.Id);
        
        CLonaCaso.clonaTicketStd(tkt.Id);
        ClonaCaso.saveOggettoCase(tkt.Id, 'Cliente non reperibile');
        ClonaCaso.checkProfile();
    }
}