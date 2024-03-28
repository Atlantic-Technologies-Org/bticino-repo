@isTest
public class TEST_BS_Trattative_Eroga_MO {

    @TestSetup
    public static void setupData(){
        Utility__c util = new Utility__c();
        util.AreeCompetenzaOwnerTrattativa__c = 'M1;M2;M3;M4';
        insert util;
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

        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Stato_Fatt__c = false;// BICSWITCHON vecchio valore true
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '09315660960';// BICSWITCHON vecchio valore 00182541005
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
        acc.Z_MacroCat__c='GG';// BICSWITCHON
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc;
        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
        Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = '03';
        tratt.Famiglia_Articolo__c='Famiglia';
        tratt.Tipo_Trattativa__c = '05';
        tratt.Modalita_Recupero__c='MR02';
        tratt.Canale__c='Sell out';
        tratt.Descrizione__c='Test';
        tratt.Cliente__c=acc.Id;
        tratt.Motivo_Spesa__c='21';
        tratt.Anno_Dal__c='2019';
        tratt.Anno_Al__c='2020';
        tratt.Mese_Al__c='11';
        tratt.Mese_Dal__c='11';
        tratt.RecordTypeId=listRt[0].Id;
        tratt.GG_Punto_Vendita__c = acc.Id;//BICSWITCHON
        tratt.Sede_Invio_MO_NC__c = acc.Id;//BICSWITCHON
        tratt.Periodo_Dal__c = System.today().addDays(-10);//BICSWITCHON
        tratt.Periodo_Al__c = System.today().addDays(+10);//BICSWITCHON

        insert tratt;
        String idDeleted = tratt.Id;
        delete tratt;

        BS_Trattative_Eroga_MO.erogaMO(idDeleted);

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
        tratt2.GG_Punto_Vendita__c = acc.Id;//BICSWITCHON
        tratt2.Sede_Invio_MO_NC__c = acc.Id;//BICSWITCHON
        tratt2.Periodo_Dal__c = System.today().addDays(-10);//BICSWITCHON
        tratt2.Periodo_Al__c = System.today().addDays(+10);//BICSWITCHON
        insert tratt2;
        BS_Trattative_Eroga_MO.erogaMO(tratt2.Id);
        tratt2.Modalita_Recupero__c='MR01';
        //update tratt2;
        //BS_Trattative_Eroga_MO.erogaMO(tratt2.Id);
        tratt2.Da_cumulare__c = true;//BICSWITCHON
        update tratt2;//BICSWITCHON
        BS_Trattative_Eroga_MO.erogaMO(tratt2.Id);//BICSWITCHON
    }
}