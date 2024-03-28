@isTest
public class TEST_BS_StampaVisualforce {
    @isTest
    public static void test01(){
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;
        
        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '00182541005';
        acc.Z_Codice_Fiscale__c = '';
        acc.BillingStreet = 'VIA PROVA 27';
        acc.BillingCity = 'VARESE';
        acc.BillingPostalCode = '21100';
        acc.BillingState = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_CAP_Sede_Legale__c = '21019';
        acc.Z_Localita_sede_legale__c = 'VARESE';
        acc.Z_Provincia_sede_legale__c = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_Macrocategoria__c = 'ST';
        insert acc;

        /*Contact con = new Contact();
        con.LastName='Test';
        con.FirstName='Test';
        con.Title='Mr.';
        con.Email='Test1@test.it';
        insert con;*/
        
        Opportunity opp = new Opportunity();
        opp.Name = 'Test';
        opp.AccountId=acc.Id;
        opp.DaAssegnare__c=true;
        opp.StageName='Qualifica';
        opp.CloseDate= date.today().addDays(1);
        opp.Stato__c = 'Vendita';
        //opp.Contact__c = con.Id;
        insert opp;

        List<Z_Offerta__c> listOff = new List<Z_Offerta__c>();
        Z_Offerta__c off = new Z_Offerta__c();
        off.Z_Stato__c=Cost.OFFERTA_STAGE_InOfferta;
        off.Name = System.currentTimeMillis()+'-001';
        off.Z_Tipo__c=Cost.RP_SISTEMA_QUADRI;
        off.Z_Listino__c = null;
        off.Z_Preventivista__c  = UserInfo.getUserId();
        off.Opportunity__c = opp.Id;
        /*Z_Offerta__c off1 = new Z_Offerta__c();
        off1.Z_Stato__c=Cost.OFFERTA_STAGE_InOfferta;
        off1.Name = System.currentTiWmeMillis()+'-002';
        off1.Z_Tipo__c=Cost.RP_SISTEMA_QUADRI;
        off1.Z_Listino__c = null;
        off1.Z_Preventivista__c  = UserInfo.getUserId();
        off1.Opportunity__c = opp.Id;
        listOff.add(off);listOff.add(off1);*/
        insert off;

        
        Utility__c ut = new Utility__c();
        ut.Name ='Test';
        ut.Z_OrgWideEmailAddress__c='test@test.it';
        insert ut;
        
        Offerta__c ofCS = new Offerta__c();
        ofCS.Name ='Test';
        ofCS.StatiPDF__c='In Offerta,Elaborata';
        insert ofCS;
        Test.startTest();
        BS_StampaVisualforce controller1 = new BS_StampaVisualforce(new ApexPages.StandardController(opp));
        controller1.preventivi4negoziazione();
        controller1.valorizzaAccount();
        controller1.valorizzaAccountId();
        controller1.viewDetail();
        controller1.printDetail();
        controller1.printDef();
        controller1.save();
        controller1.saveAndSend();
        controller1.send();
        //pageName= '/apex/BS_OpportunityStampa?parString='+parString+'&selectedAccountId='+accountId+'&oppId='+oppId+'&sNegoziazione='+sNegoziazione;
        
        BS_StampaVisualforce controller2 = new BS_StampaVisualforce(new ApexPages.StandardController(opp));
        controller2.viewDetail();
        controller2.indietro();
        controller2.annulla();
        Test.stopTest();
       
        
    }

}