@isTest
public class TestClassTask {

    static testMethod void CreaImpiantoFiglio() {

        Z_ImpCritico__c impCr = [select id
                                from    Z_ImpCritico__c
                                limit   1];

        Test.startTest();

        Task tObj = new Task(  Subject = Cost.subjectImpFiglio,
                                whatId  = impCr.Id);
        insert tObj;

        Test.stopTest();
    }

    static testMethod void SendMailImportFatt_Fail(){

        Test.startTest();

        Z_Cap__c cap = [select  id, Name, Z_Localit__c, Z_provincia__c
                        from    Z_Cap__c
                        limit   1];

        //Creazione cliente
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert acc;

        //Creazione Negoziazione
        Trattativa__c trat = TestMethod_Data.createTrattativaGenericNOInsert(Cost.TRATT_FASE_NEGOZ, Cost.CANALE_SELLIN, Cost.FAMIGLIA,
                                                                            Cost.NEGOZIAZIONE_01, Cost.TRATT_MR01, acc);
        trat.Sede_Invio_MO_NC__c = acc.Id;
        trat.Periodo_Dal__c=System.today();
        trat.Periodo_Al__c=System.today().addDays(1);
        insert trat;

        Task taskObj = new Task(Subject = Cost.TASK_CONF_FATT_TRATT,
                                Status  = Cost.TASK_STAGE_COMPLETATA,
                                whatId  = trat.Id);

        //Rimozione template da custom setting
        Email__c emailCS = [select  id
                            from    Email__c
                            limit 1];

        emailCS.MailConfFattPeriodo__c = null;
        update emailCS;

        try{
            insert taskObj;
            system.assert(false, 'Attesa eccezione per assenza modello email');

        }catch(Exception e){

            String errMsg = e.getMessage();

            system.assert(errMsg.contains(TaskHandler.SendMailImportFattErrMsg),
                    'Attesa eccezione per ['+TaskHandler.SendMailImportFattErrMsg+'] invece di ['+errMsg+']');
        }

        Test.stopTest();
    }

    static testMethod void SendMailImportFatt_OK(){

        Test.startTest();

        Z_Cap__c cap = [select  id, Name, Z_Localit__c, Z_provincia__c
        from    Z_Cap__c
        limit   1];

        //Creazione cliente
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert acc;

        //Creazione Negoziazione
        Trattativa__c trat = TestMethod_Data.createTrattativaGenericNOInsert(Cost.TRATT_FASE_NEGOZ, Cost.CANALE_SELLIN, Cost.FAMIGLIA,
                Cost.NEGOZIAZIONE_01, Cost.TRATT_MR01, acc);
        trat.Sede_Invio_MO_NC__c = acc.Id;
        trat.Periodo_Dal__c=System.today();
        trat.Periodo_Al__c=System.today().addDays(1);
        insert trat;

        Task taskObj = new Task(Subject = Cost.TASK_CONF_FATT_TRATT,
                Status  = Cost.TASK_STAGE_COMPLETATA,
                whatId  = trat.Id);

        insert taskObj;

        Test.stopTest();
    }

    @testSetup
    static void generateData(){

        Id RecordTypeIdImpianto = Schema.SObjectType.Z_ImpCritico__c.getRecordTypeInfosByDeveloperName().get(Cost.recType_ImpCritico).getRecordTypeId();

        Z_ImpCritico__c impCr = new Z_ImpCritico__c(RecordTypeId                    = RecordTypeIdImpianto,
                                                    Z_CodiceImpianto__c             = 'codImp',
                                                    Z_SommaTaskImpiantiCritici__c   = '0');
        insert impCr;

        //Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;

        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;

        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;

        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;

        Server__c servCS = TestMethod_Data.createServerCS();
        insert servCS;

        //Creazione custom setting per escludere campagna privacy contatto
        TestMethod_Data.createCampaignCustomSetting();
        GestioneParcoClienti__c gpc = new GestioneParcoClienti__c(flag_disattiva_trigger_e_reg_conv__c = true);
        insert gpc;

        Emailtemplate emTemplPrivacy, emTempFattPeriodo;

        system.runAs(new User(Id=userInfo.getUserId())){
            //creazione email template
            emTemplPrivacy = TestMethod_Data.createEmailTemplate('MyFakeDevName');
            insert emTemplPrivacy;

            emTempFattPeriodo = TestMethod_Data.createEmailTemplate('MyFakeDevNamePeriodo');
            insert emTempFattPeriodo;
        }

        //Inserimento custom setting email
        Email__c emCS               =   TestMethod_Data.createEmailCustomSetting();
        emCS.MailErrInvioPrivacy__c =   emTemplPrivacy.developerName;
        emCS.MailConfFattPeriodo__c =   emTempFattPeriodo.developerName;
        update emCS;
    }
 }