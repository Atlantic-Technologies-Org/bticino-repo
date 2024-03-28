@isTest
public class TEST_BS_Trattative_Eroga_Articoli {

    @testSetup
    static void dataCreator(){
        Utility__c util = new Utility__c();
        util.AreeCompetenzaOwnerTrattativa__c = 'M1;M2;M3;M4';
        insert util;

        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;

        List<Account> accToInsert = new List<Account>();
        Account acc = new Account();
        acc.Name = 'Acc dataCreator';
        acc.Z_Partita_IVA__c = '09315660960';//BICSWITCHON vecchio valore 10991860155
        acc.Z_Codice_Fiscale__c = 'ertert54e45e456f';
        acc.BillingStreet = 'VIA PROVA 27';
        acc.BillingCity = 'GENOVA';
        acc.BillingPostalCode = '21110';
        acc.BillingState = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_CAP_Sede_Legale__c = '21110';
        acc.Z_Localita_sede_legale__c = 'GENOVA';
        acc.Z_Provincia_sede_legale__c = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Macrocategoria__c='ST';
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c = 'Test';
        acc.Z_MacroArea__c ='M1';
        acc.Z_MacroCat__c = 'GG';
        acc.Z_Stato_Fatt__c=false;
        acc.Z_IdCliente__c='9999-00';
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        accToInsert.add(acc);

        Account acc2 = new Account();
        acc2.Name = 'Acc dataCreatorNoOtherData';
        acc2.Z_Partita_IVA__c = '09315660960';//BICSWITCHON vecchio valore 10991860145
        acc2.Z_Codice_Fiscale__c = 'erttre54e45e456f';
        acc2.BillingStreet = 'VIA tal dei tali 27';
        acc2.BillingCity = 'Milano';
        acc2.BillingPostalCode = '21110';
        acc2.BillingState = 'MI';
        acc2.BillingCountry = 'IT';
        acc2.Z_CAP_Sede_Legale__c = '21110';
        acc2.Z_Localita_sede_legale__c = 'Milano';
        acc2.Z_Provincia_sede_legale__c = 'MI';
        acc2.BillingCountry = 'IT';
        acc2.Z_Descrizione_Nazione__c = nazione.Id;
        acc2.Z_Macrocategoria__c='GG';
        acc2.Z_Da_Prospect__c = true;
        acc2.Z_Codice_Servizi__c = 'Tests';
        acc2.Z_MacroArea__c ='M1';
        acc2.Z_MacroCat__c = 'GG';
        acc2.Z_Stato_Fatt__c=false;
        acc2.Z_IdCliente__c='9999-01';
        acc2.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc2.sede_invio_NC__c = true;//BICSWITCHON
        acc2.sede_invio_extrasconto__c = true;//BICSWITCHON
        accToInsert.add(acc2);

        insert accToInsert;
    }

	@isTest
    public static void Test01(){
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;
        
        /*Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Stato_Fatt__c = false;
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '09315660960';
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
        acc.Z_MacroCat__c = 'GG';
        insert acc;*/

        List<Account> accList = [SELECT Id FROM Account WHERE Name = 'Acc dataCreator' LIMIT 1];
        Account acc = accList[0];

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
        Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = '03';
        tratt.Famiglia_Articolo__c='Famiglia';
        tratt.Tipo_Trattativa__c = '05';
        tratt.Modalita_Recupero__c='MR02';
        tratt.Canale__c='Sell out';
        tratt.Descrizione__c='Test 2';
        tratt.Cliente__c=acc.Id;
        tratt.Motivo_Spesa__c='21';
        tratt.Anno_Dal__c='2019';
        tratt.Anno_Al__c='2020';
        tratt.Mese_Al__c='11';
        tratt.Mese_Dal__c='11';
        tratt.RecordTypeId=listRt[0].Id;
        tratt.GG_Punto_Vendita__c = acc.Id;
        tratt.Sede_Invio_MO_NC__c = acc.Id;
        tratt.ExtId4GeneraTrattative__c = 'asd';
        tratt.Periodo_Dal__c = System.today().addDays(-10);//BICSWITCHON
        tratt.Periodo_Al__c = System.today().addDays(+10);//BICSWITCHON
        insert tratt;
        String idDeleted = tratt.Id;
        delete tratt;
        
        BS_Trattative_Eroga_Articoli.erogaArticoli(idDeleted);
        
        Trattativa__c tratt2 = new Trattativa__c();
        tratt2.Fase__c = '03';
        tratt2.Famiglia_Articolo__c='Famiglia';
        tratt2.Tipo_Trattativa__c = '05';
        tratt2.Modalita_Recupero__c='MR02';
        tratt2.Canale__c='Sell out';
        tratt2.Descrizione__c='Test';
        tratt2.Cliente__c=acc.Id;
        tratt2.Motivo_Spesa__c='21';
        tratt2.Anno_Dal__c='2019';
        tratt2.Anno_Al__c='2020';
        tratt2.Mese_Al__c='11';
        tratt2.Mese_Dal__c='11';
        tratt2.RecordTypeId=listRt[0].Id;
        tratt2.GG_Punto_Vendita__c = acc.Id;
        tratt2.Sede_Invio_MO_NC__c = acc.Id;
        tratt2.ExtId4GeneraTrattative__c = 'asd';
        tratt2.Periodo_Dal__c = System.today().addDays(-10);//BICSWITCHON
        tratt2.Periodo_Al__c = System.today().addDays(+10);//BICSWITCHON
        insert tratt2;
        BS_Trattative_Eroga_Articoli.erogaArticoli(tratt2.Id);
        tratt2.Modalita_Recupero__c='MR01';
        update tratt2;
        BS_Trattative_Eroga_Articoli.erogaArticoli(tratt2.Id);

        //BICSWITCHON
        tratt2.Tipo_Trattativa__c = '08';
        tratt2.Modalita_Recupero__c='MR01';
        update tratt2;
        //acc.Z_Stato_Fatt__c=true;
        //update acc;
        BS_Trattative_Eroga_Articoli.erogaArticoli(tratt2.Id);

        /*tratt2.Tipo_Trattativa__c = '06';
        update tratt2;
        BS_Trattative_Eroga_Articoli.erogaArticoli(tratt2.Id);*/
    }
}