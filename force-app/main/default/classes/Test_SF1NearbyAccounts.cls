@isTest
public class Test_SF1NearbyAccounts{

    static testMethod void testMethodNoWhatId() {

        SF1NearbyAccounts controller = new SF1NearbyAccounts();

        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Account acc = new Account();

        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '00182541005';
        acc.Z_Codice_Fiscale__c = '';
        acc.BillingStreet = 'VIA PROVA 27';
        acc.BillingCity = 'VARESE';
        acc.BillingPostalCode = '21100';
        acc.BillingState = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Z_CAP_Sede_Legale__c = '21019';
        acc.Z_Localita_sede_legale__c = 'VARESE';
        acc.Z_Provincia_sede_legale__c = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_Macrocategoria__c='ST';

        insert acc;

        List<RecordType> rt = [SELECT Id FROM RecordType WHERE DeveloperName='ProgettoBozza'];
        Z_Progetto__c prg = TestMethod_Data.createProgetto();
        prg.Trimestre_primo_ordine__c = 'Q3 - 2020';
        prg.RecordTypeId = rt[0].Id;
        prg.Z_Account__c = acc.Id;
        prg.Z_Nazione__c = 'IT';
        insert prg;

        Date dtToday = Date.today();
        Date dtFuture = dtToday.addDays(2);
        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE DeveloperName='Lavoro' AND sObjectType='Opportunity'];

        Opportunity oppty =  new Opportunity(
            RecordTypeId = listRt[0].Id,
            AccountId = acc.Id,
            Z_Canale__c                 = Cost.CANALE_SELLIN,
            Z_Famiglia_Articolo__c      = Cost.FAMIGLIA,
            Name                        = 'Generic oppty',
            Z_Valido_dal__c             = dtToday,
            Z_Val_al__c                 = dtFuture,
            Z_Val_Year_Dal__c='2019',
    		Z_Val_Year_Al__c='2019',
    		Z_Val_Month_Dal__c='01',
    		Z_Val_Month_Al__c='12',
            Cantiere_citta__c = 'Milano',
            Cantiere_provincia__c = 'MI',
            Cantiere_Nazione__c = 'Italia',
            StageName='Qualifica',
            CloseDate= date.today().addDays(1),
            Stato__c = 'Vendita'
		);
        insert oppty;

         Map<String,Decimal> testMap = SF1NearbyAccounts.getInitProject(prg.Id);

          Account testAccount = SF1NearbyAccounts.getAccount(acc.Id);

          SF1NearbyAccounts.GoogleMapObject wrapper1 =new SF1NearbyAccounts.GoogleMapObject(acc, prg, oppty);
          String lat= '9.0000';
          String lon= '45.000';
          String radius= '1';
          List<String> stringObjects = new List<String>();
          stringObjects.add('Account');
          stringObjects.add('Lavoro');
          //stringObjects.add('Opportunity');

          List<String> filterList = new List<String>();
          filterList.add('nomeAcc');
          filterList.add('nomeUs');
          filterList.add('ST');
          filterList.add('prova');

          List<SF1NearbyAccounts.GoogleMapObject> testWrapper = SF1NearbyAccounts.getNearbyEntities(lat, lon, radius, stringObjects,  filterList);



    }

    static testMethod void logNavigator() {

        NavigatorLog__c navLog = new NavigatorLog__c();
        navLog.appCodeName__c='Mozilla';
        navLog.appName__c='Netscape';
        navLog.appVersion__c='5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/72.0.3626.119 Safari/537.36';
        navLog.cookieEnabled__c=true;
        navLog.language__c='it-IT';
        navLog.onLine__c=true;
        navLog.openTime__c='0.477';
        navLog.platform__c='Win32';
        navLog.product__c='Gecko';
        navLog.userAgent__c='Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/72.0.3626.119 Safari/537.36';
        SF1NearbyAccounts.saveMapInfo(navLog,'');
     }


}