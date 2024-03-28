/**
 * Created by GVitanza on 15/10/2020.
 */

@IsTest
public class EmailContentControllerTest {
    @testSetup
    public static void generateData(){

        Z_CAP__c cap;
        Z_Nazione__c nazione;

        //Creo il cap, la nazione e il codice oggetto per l'entità account
        cap = TestMethod_Data.createCAP();
        insert cap;

        nazione = TestMethod_data.createNazione();
        insert nazione;

        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;

        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;

        //********** Inizio Creazione listino ed estensione RR ***********

        List<Z_Listino__c> listExt = new List<Z_Listino__c>();
        List<Pricebook2> listPb = new List<Pricebook2>();
        TestMethod_Data.createListinoEstensione(Cost.Listino_RR,listExt, listPb);

        //********** Fine Creazione listino ed estensione RR ***********

        //Creazione custom setting email
        TestMethod_Data.createEmailCustomSetting();

        //Usato per la generazione dei contatti
        TestMethod_Data.createCampaignCustomSetting();

        //Creazione custom setting casi
        Casi__c casiCS =  TestMethod_Data.createCasiCustomSetting();
        casiCS.MaxNumTentativi__c 		= 3;
        casiCS.PriorityHigh__c 			= 'Alta';
        casiCS.PriorityLow__c 			= 'Bassa';
        casiCS.ExtendMinutesUrgent__c 	= 5;
        casiCS.ExtendMinutesLow__c 		= 30;
        casiCS.ExtendMinutesHigh__c		= 15;
        insert casiCS;

        //Creazione cliente
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        acc.sede_invio_NC__c = true;
        acc.Z_Flag_SedeOmaggio__c = true;
        acc.sede_invio_extrasconto__c = true;
        acc.Z_MacroCat__c = 'IT';
        insert acc;

        //Generazione tkt
        Case tkt = TestMethod_Data.createCase();
        tkt.AccountId = acc.Id;
        insert tkt;

        Contact con		= TestMethod_Data.creaContact();
        con.AccountId 	= acc.Id;
        con.Email		= 'test@myEmail.org';
        insert con;
    }

    static testMethod void EmailContentCtrl(){

        Case ticket = [select Id
        from Case
        limit 1];

        Email__c emailCS = [select id, IDProfiloBO__c
        from Email__c
        limit 1];
        emailCS.IDProfiloBO__c = UserInfo.getProfileId();
        update emailCS;

        Test.startTest();
        // Impostazioni pagina per il passaggio dei parametri
        PageReference pageEmail = Page.emailContent;
        Test.setCurrentPage(pageEmail);

        // Istanzio la classe
        EmailContentController that = new EmailContentController();
        that.postController();

        ApexPages.currentPage().getParameters().put('caseId', ticket.Id);
        that = new EmailContentController();
        that.postController();

        //Creo gli allegati
        Attachment att;
        for(integer i=0;i<3;i++){
            att = new Attachment();
            att.Name = 'FileTest'+i+'.txt';
            att.Body = Blob.valueof('TestBlob');
            //Aggiungo il file alla lista degli allegati
            that.newAttachments.add(att);
        }
        that.addAttachment();

        that.listCustAtt.get(0).selected = false;
        that.listCustAtt.get(1).selected = true;
        that.removeAttachment();

        // Test Metodi
        if(!that.allegati.isEmpty()){
            that.cancel();
        }

        att = att.clone(false);
        that.addAttachment();
        that.templateSms();

        att = att.clone(false);
        that.addAttachment();
        that.templateFax();

        att = att.clone(false);
        that.addAttachment();
        that.templateEmail();

        that.email.CcAddress    = 'test@test.test';
        that.email.BccAddress   = 'test@test.test';
        that.email.Subject      = 'TestSubject';
        that.email.TextBody     = 'BodyTest';
        that.email.ToAddress    = 'testTo@test.test';

        att = new Attachment();
        att.Name = 'FileTest.txt';
        att.Body = Blob.valueof('TestBlob');
        that.newAttachments.add(att);
        that.addAttachment();

        WFCAFGUtilities.stop = false;
        that.sendEmail();
        that.backToCase();

        //22/09/2011:ABorsani: aggiunta copertura metodi mancanti
        that.addEmail();
        that.removeEmail();

        Test.stopTest();
    }
}