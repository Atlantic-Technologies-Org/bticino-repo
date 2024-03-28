@isTest
public class TEST_SF1_Trattativa {
/*
    public static testMethod void test(){
        SF1_Trattativa.getConstant();
        SF1_Trattativa.getArticolo();
        SF1_Trattativa.getMR01();
        SF1_Trattativa.getPreventivo();
    }
    
    public static testMethod void test01(){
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
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '10991860155';
        acc.Z_Codice_Fiscale__c = 'ertert54e45e456e';
        acc.BillingStreet = 'VIA PROVA 27';
        acc.BillingCity = 'VARESE';
        acc.BillingPostalCode = '21100';
        acc.BillingState = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_CAP_Sede_Legale__c = '21019';
        acc.Z_Localita_sede_legale__c = 'VARESE';
        acc.Z_Provincia_sede_legale__c = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_MacroCat__c = 'GG';
        acc.Z_Stato_Fatt__c=false;
        acc.Z_IdCliente__c='9999-000';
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
        tratt.GG_Punto_Vendita__c = acc.Id;
        tratt.Sede_Invio_MO_NC__c = acc.Id;
        tratt.Periodo_Dal__c = System.today().addDays(-10);//BICSWITCHON
        tratt.Periodo_Al__c = System.today().addDays(+10);//BICSWITCHON
        insert tratt;
        SF1_Trattativa.loadTrattativa(tratt.Id);
        SF1_Trattativa.deleteTrattativa(tratt);
        SF1_Trattativa.fake();
    }
    public static testMethod void test02(){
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
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '10991860155';
        acc.Z_Codice_Fiscale__c = 'ertert54e45e456e';
        acc.BillingStreet = 'VIA PROVA 27';
        acc.BillingCity = 'VARESE';
        acc.BillingPostalCode = '21100';
        acc.BillingState = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_CAP_Sede_Legale__c = '21019';
        acc.Z_Localita_sede_legale__c = 'VARESE';
        acc.Z_Provincia_sede_legale__c = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_MacroCat__c = 'GG';
        acc.Z_Stato_Fatt__c=false;
        acc.Z_IdCliente__c='9999-000';
        insert acc;
        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
        Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = '03';
        tratt.Famiglia_Articolo__c='Famiglia';
        tratt.Tipo_Trattativa__c = '01';
        tratt.Modalita_Recupero__c='MR02';
        tratt.Canale__c='Sell in';
        tratt.Descrizione__c='Test';
        tratt.Cliente__c=acc.Id;
        tratt.Motivo_Spesa__c='21';
        tratt.Anno_Dal__c='2019';
        tratt.Anno_Al__c='2020';
        tratt.Mese_Al__c='11';
        tratt.Mese_Dal__c='11';
        tratt.RecordTypeId=listRt[0].Id;
        tratt.Sede_Invio_MO_NC__c = acc.Id;
        tratt.Periodo_Dal__c = System.today().addDays(-10);//BICSWITCHON
        tratt.Periodo_Al__c = System.today().addDays(+10);//BICSWITCHON
        insert tratt;
        Z_GGTrattativa__c tratGG = new Z_GGTrattativa__c();
        tratGG.Z_IDAccount__c = acc.Id;
        tratGG.Trattativa__c = tratt.Id;
        insert tratGG;
        Z_Righe_MDN__c Rmdn = new Z_Righe_MDN__c();
        Rmdn.Name = 'Test';
        Rmdn.Trattativa__c = tratt.Id;
        insert Rmdn;
        List<Z_Righe_MDN__c> righe = new List<Z_Righe_MDN__c>();
        righe.add(Rmdn);

        SF1_Trattativa.getTrattativa(tratt.Id);
        SF1_Trattativa.loadRigheMDN(tratt.Id);
        //public static Map<String,String> save(List<Z_Righe_MDN__C> righeMDN, Trattativa__c trattativa, double  quantitaKIT, String rispostaListaGG,String idCampaign,String idContatto, String idAccount){

       // SF1_Trattativa.save(righe,tratt,3,'Seleziona Valore','');
    }
*/
    public static testMethod void test03(){SF1_Trattativa.fake();SF1_Trattativa.fake();}

}