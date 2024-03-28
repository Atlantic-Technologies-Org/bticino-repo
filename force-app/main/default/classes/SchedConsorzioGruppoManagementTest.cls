/**
 * Created by mmarinelli on 25/05/2022.
 */
@IsTest
public class SchedConsorzioGruppoManagementTest {

    static testmethod void test1(){
        Date dToday = Date.today();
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
        GestioneParcoClienti__c gpc = new GestioneParcoClienti__c();
        gpc.flag_disattiva_trigger_e_reg_conv__c = false;

        insert gpc;
        Emailtemplate emTempl;

        system.runAs(new User(Id=userInfo.getUserId())){
            //creazione email template
            emTempl = TestMethod_Data.createEmailTemplate('MyFakeDevName');
            insert emTempl;
        }

        //Inserimento custom setting email
        Email__c emCS = TestMethod_Data.createEmailCustomSetting();
        emCS.MailErrInvioPrivacy__c = emTempl.developerName;
        update emCS;

        //Generazione custom setting per trigger intervento_AU_Approvazione
        Utility__c utCS = TestMethod_Data.createUtilityCustomSetting();
        /*utCS.AreeCompetenzaOwnerTrattativa__c = 'fake';*/
        update utCS;

        //Creazione cliente installatore
        Account accCAT = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        //Account accCAT = TestMethod_Data.createAccount();
        accCAT.Name = 'accCAT';
        accCAT.Z_Macrocategoria__c = Cost.MACROCAT_CAT;
        accCAT.Data_NewConsorzio__c = dToday;
        accCAT.Data_newFlagConsorzio__c = dToday;
        accCAT.Data_NewGruppo__c = dToday;
        accCAT.Data_newFlagGruppo__c = dToday;
        insert accCAT;
        Test.startTest();
        Datetime dt = Datetime.now().addMinutes(1);
        String CRON_EXP = '0 '+ dt.minute() + ' * ' + dt.day() + ' ' + dt.month() + ' ? ' + dt.year();
        String jobId = System.schedule('SchedConsorzioGruppoManagement',CRON_EXP,new SchedConsorzioGruppoManagement());
        Test.stopTest();
    }
}