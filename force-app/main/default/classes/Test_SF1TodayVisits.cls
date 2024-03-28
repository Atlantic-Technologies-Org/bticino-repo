@isTest
public class Test_SF1TodayVisits{

    static testMethod void testMethodNoWhatId() {

        SF1TodayVisits controller = new SF1TodayVisits();
        Event event = new Event( Subject = 'Test Event', StartDateTime=System.today(), EndDateTime=System.today()+5);
        insert event;
        SF1TodayVisits.CustomEvent wrp=new SF1TodayVisits.CustomEvent(event,'ObjectName','EventName');
        List<SF1TodayVisits.CustomEvent> customList = SF1TodayVisits.getTodayEvents();
    }

    static testMethod void testMethodWhatId() {

        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;

        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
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

        // Modifica per Sede Legale
        acc.Z_CAP_Sede_Legale__c = '21019';
        acc.Z_Localita_sede_legale__c = 'VARESE';
        acc.Z_Provincia_sede_legale__c = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_Macrocategoria__c='ST';

        insert acc;

        Opportunity opp = new Opportunity();

        Event event = new Event( Subject = 'Test Event', StartDateTime=System.today(), EndDateTime=System.today()+5,WhatId = acc.Id);
        insert event;

        SF1TodayVisits.CustomEvent wrp=new SF1TodayVisits.CustomEvent(event,'ObjectName','EventName');
        List<SF1TodayVisits.CustomEvent> customList = SF1TodayVisits.getTodayEvents();

        Opportunity oppty = TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_01, 'Qualifica', Cost.CANALE_SELLIN, Cost.FAMIGLIA, Cost.MR04);
        oppty.Name='Test OPPTY NO ACC';
        oppty.CloseDate=System.today()+5;
        oppty.Z_Val_Year_Dal__c='2019';
        oppty.Z_Val_Year_Al__c='2019';
        oppty.Z_Val_Month_Dal__c='01';
        oppty.Z_Val_Month_Al__c='12';
        oppty.CloseDate= date.today().addDays(1);
        oppty.Stato__c = 'Vendita';
        //Inserimento trattativa associata ad un cliente
        insert oppty;
        Event event2 = new Event( Subject = 'Test Event', StartDateTime=System.today(), EndDateTime=System.today()+5,WhatId = oppty.Id);
        insert event2;

        SF1TodayVisits.CustomEvent wrp2=new SF1TodayVisits.CustomEvent(event2,'ObjectName','EventName');
        List<SF1TodayVisits.CustomEvent> customList2 = SF1TodayVisits.getTodayEvents();


        List<RecordType> rt = [SELECT Id FROM RecordType WHERE DeveloperName='ProgettoBozza'];
        Z_Progetto__c prg = TestMethod_Data.createProgetto();
        prg.Trimestre_primo_ordine__c = 'Q3 - 2020';
        prg.RecordTypeId = rt[0].Id;
        prg.Z_Account__c = acc.Id;
        prg.Z_Nazione__c = 'IT';
        insert prg;

        Event event3 = new Event( Subject = 'Test Event', StartDateTime=System.today(), EndDateTime=System.today()+5,WhatId = prg.Id);
        insert event3;
        SF1TodayVisits.CustomEvent wrp3=new SF1TodayVisits.CustomEvent(event3,'ObjectName','EventName');
        List<SF1TodayVisits.CustomEvent> customList3 = SF1TodayVisits.getTodayEvents();

        //Account getJSONAccount = SF1TodayVisits.getJSONAccount(acc.Id);
        //Integer getNumMarkAttr = SF1TodayVisits.getNumMarkAttr(acc.Id);


    }
}