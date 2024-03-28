@isTest
public class TEST_BS_GestioneGruppoPreventivo {
    static TestMethod void Bs_GestioneGruppoPreventivo(){
        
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
        
        Opportunity opp1 = new Opportunity();
        opp1.Name = 'Test';
        opp1.AccountId=acc.Id;
        opp1.DaAssegnare__c=true;
        opp1.StageName='Qualifica';
        opp1.CloseDate= date.today().addDays(1);
        opp1.Stato__c = 'Vendita';
        insert opp1;
        Z_Offerta__c off1 = new Z_Offerta__c();
        off1.Z_Stato__c=Cost.OFFERTA_STAGE_InOfferta;
        off1.Name = 'Test-002';
        off1.Z_Tipo__c=Cost.RP_SISTEMA_QUADRI;
        off1.Z_Normativa__c='Test';
        off1.Z_Listino__c = null;
        off1.Z_Preventivista__c  = UserInfo.getUserId();
        off1.Opportunity__c = opp1.Id;
        insert off1;
        Z_Gruppo_offerta__c gruppo = new Z_Gruppo_offerta__c();
        gruppo.Name = 'Test';
        gruppo.Z_Offerta__c=off1.Id;
        gruppo.Z_QuadroMontatoCablato__c=true;
        insert gruppo;

        
       BS_GestioneGruppoPreventivoController.getGruppiPreventivo(off1.Id);
   
    }
}