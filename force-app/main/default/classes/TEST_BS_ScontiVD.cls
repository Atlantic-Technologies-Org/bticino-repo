@isTest
public class TEST_BS_ScontiVD {
    
    static testMethod void test_WS_CondizioniCliente(){
        
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c = 'Cliente';
        co.Z_Ultimo_Utilizzato__c = 1;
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
        acc.Z_CAP_Sede_Legale__c = '21019';
        acc.Z_Localita_sede_legale__c = 'VARESE';
        acc.Z_Provincia_sede_legale__c = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_Macrocategoria__c = 'ST';
        acc.Z_IDCLIENTE__C = '1234-001';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c = 'Test';        
        insert acc;
        
        Test.startTest();
        Test.setMock(System.WebserviceMock.class, new WS_CondizioniClienteMock());
        User currUs = BS_ScontiVD.getCurrentUser();
        Account acc1 = BS_ScontiVD.getAccount(acc.Id);
        
        list <BS_ScontiVD.EsicResult> res = BS_ScontiVD.WsSconti(acc.Z_IDCLIENTE__C);
        
        WS_CondizioniCliente.getCondAnagClienteResponse getcod = new WS_CondizioniCliente.getCondAnagClienteResponse();
        WS_CondizioniCliente.getCondAnagCliente getcodr = new WS_CondizioniCliente.getCondAnagCliente();

        WS_CondizioniCliente.CondizioniClientePort wsCC = new WS_CondizioniCliente.CondizioniClientePort();

        WS_CondizioniCliente.outputCondizioniCliente[] listOcc = wsCC.getCondAnagCliente(1,1,'art');

        //WS_CondizioniCliente.outputCondizioniCliente[] resArray = new WS_CondizioniCliente.getCondAnagCliente(1,1,'Stringa');
        //public WS_CondizioniCliente.outputCondizioniCliente[] getCondAnagCliente(Integer clienteSf,Integer destSf,String articolo) {
        //WS_VerificaDisponibilita.disponibilitaOrdine doWrapper = new WS_VerificaDisponibilita.disponibilitaOrdine();
        //WS_CondizioniCliente.CondizioniClientePort chiamata = new  WS_CondizioniCliente.CondizioniClientePort();
        //list < WS_CondizioniCliente.outputCondizioniCliente> risposta = chiamata.getCondAnagCliente(1,1,'CIAO');
        //WS_CondizioniCliente.outputCondizioniCliente[] resp = call.getCondAnagCliente(1,1,'');        
        Test.stopTest();
        
    }
}