@isTest
public class TEST_ControlloAbilitazioneProfili {
	@isTest
    public static void Test00(){
        //ControlloAbilitazioneProfili cnt = new ControlloAbilitazioneProfili();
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
        acc.Z_Macrocategoria__c = 'ST';
        acc.Z_MacroCat__c = 'GG';
        acc.Z_Stato_Fatt__c=false;
        acc.Z_IdCliente__c='9999-000';
        insert acc;        
        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
        //List<RecordType> listRt1 = [SELECT Id FROM RecordType WHERE Name='Sellout Continuativa Aperta' AND sObjectType='Trattativa__c'];

        List<Profile> prof = [SELECT Id, Name FROM Profile WHERE Name = 'Z_FTC_MKT'];
        List<User> u3 = [SELECT Id FROM User WHERE UserName IN ('fabio.vivoli@bticino.it.quality','fabio.vivoli@bticino.it')];
        Z_Abilitazioni_MDN__c abil = new Z_Abilitazioni_MDN__c();
        //abil.Name='Test';
        abil.Z_Attiva__c=true;
        abil.Z_Region__c='M3';
        abil.Z_MDN__c ='05';
        abil.Z_ModalitaRecupero__c='MR02';
        abil.Z_BloccoErogazioniDa__c=date.newInstance(2019, 1, 1);
        abil.Z_BloccoErogazioniA__c=date.newInstance(2019, 12, 31);
        insert abil;
        Z_Abilitazione_Profili_MDN__c abilProf = new Z_Abilitazione_Profili_MDN__c();
        abilProf.Z_Nome_profilo__c=prof[0].Name;//'Z_FTC_MKT';
        abilProf.Z_Operazione__c='Creazione';
        //abilProf.Name='Test';
        abilProf.Abilitazioni_MDN__c=abil.Id;
        abilProf.Z_Id_profilo__c=prof[0].Id;
        insert abilProf;


        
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
        tratt.Sede_Invio_MO_NC__c = acc.id;
        tratt.Periodo_Dal__c=System.today();
        tratt.Periodo_Al__c=System.today().addDays(1);
        insert tratt;
        Map<Id,Trattativa__c> mapTest = new Map<Id,Trattativa__c>();
        mapTest.put(tratt.Id,tratt);
        system.runAs(u3[0]){
            ControlloAbilitazioneProfili.checkProfile(tratt.Id);
            ControlloAbilitazioneProfili.generateKey(abil);
            ControlloAbilitazioneProfili.generateKey(abilProf);
            ControlloAbilitazioneProfili.createMsgBlocco(abil,tratt);
            ControlloAbilitazioneProfili.checkErogazione(mapTest);
        }
        
        
    }
}