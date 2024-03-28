/**
COPRE LE CLASSI:
					BS_NuovoAccordo.cls
					BS_AccordiStudioCreaDaCliCoinv.cls
**/

@isTest
private class Test_BS_NuovoAccordo {

	@isTest static void test_method_one() {
        
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c = 'Cliente';
        co.Z_Ultimo_Utilizzato__c = 1;
        insert co;
        
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        
		Account acc = new Account();
		acc.Z_Stato_Fatt__c = true;
        acc.Name = 'Acc test';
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
        acc.Z_Macrocategoria__c='ST';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c = 'Test';       
		insert acc;

		List<RecordType> rt = [SELECT Id FROM RecordType WHERE DeveloperName='ProgettoBozza'];
        Z_Progetto__c prg = TestMethod_Data.createProgetto();
        prg.Trimestre_primo_ordine__c = 'Q3 - 2020';
        prg.RecordTypeId = rt[0].Id;
        prg.Z_Account__c = acc.Id;
		prg.Z_Nazione__c = 'IT';
		prg.Name = 'Prg';
		prg.Z_Nazione__c = 'IT';
        insert prg;

		Z_Clienti_Coinvolti__c cc = new Z_Clienti_Coinvolti__c();
		cc.Z_Progetto__c = prg.Id;
		cc.Z_Account__c = acc.Id;
		cc.Z_Ruolo_Cliente__c = 'Costruttore';
		insert cc;


		UserPermission__c cs = new UserPermission__c();
		cs.CreaAccImm__c='fake test';
		insert cs;
		BS_NuovoAccordo.getUserInfo();

		User us = [select Z_Area__c from User where id =: userInfo.getUserId()];
		System.debug(us.Z_Area__c);

		cs.CreaAccImm__c=us.Z_Area__c;
		update cs;
		BS_NuovoAccordo.getUserInfo();
		BS_NuovoAccordo.getCliAccStd(prg.Id);
		BS_NuovoAccordo.getCliAccImm(prg.Id);
		BS_NuovoAccordo.getLinkAccImm(prg.Id, cc.Id, false);
		BS_NuovoAccordo.getLinkAccStd(prg.Id, cc.Id, true);

		prg.Z_Accordo_S_Tecnico__c = 'ACCORDO STUDIO TECNICO';
        update prg;
		BS_NuovoAccordo.getUserInfo();
		BS_NuovoAccordo.getCliAccStd(prg.Id);
		BS_NuovoAccordo.getCliAccImm(prg.Id);
		BS_NuovoAccordo.getLinkAccImm(prg.Id, cc.Id, false);
		BS_NuovoAccordo.getLinkAccStd(prg.Id, cc.Id, true);
	}

}