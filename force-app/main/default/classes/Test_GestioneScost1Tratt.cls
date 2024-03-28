/**
*	Autore: 			MRigamonti
*	Data creazione: 	10/06/2019
*	Descrizione:		Classe di test per GestioneScost1Tratt (copertura QA 89%)
*	Modifica:
**/
@isTest
public class Test_GestioneScost1Tratt {


	static testmethod void Test_Unit1(){
        //Istruzione per ignorare il trigger Opportunity_BU_AUD_CheckModalitaRecupero
        //quando dalla console è attivo un blocco
        VariabiliStatiche.runTestForOpptyCheckModRec = true;

        //Creazione Account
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
        acc.Z_Stato_Fatt__c = false;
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
        //acc.Z_Macrocategoria__c = 'ST';
		acc.Z_MacroCat__c = 'GG';
        acc.Z_IdCliente__c='01-123';
        insert acc;
		system.debug('acc: '+acc);

        Date dtFuture=Date.today();
        dtFuture=dtFuture.addDays(2);
        //Recupero l'utente della gerarchia a cui associare la trattativa
        User u = [SELECT Name, UserName FROM User WHERE isActive = true AND UserRole.Name Like 'FTC-GG-%' AND Z_Coordinatore__c!=null LIMIT 1];

        //11/02/2016:ABorsani:unificazione modalità creazione trattativa
        //Opportunity oppty01 = TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_01, Cost.STAGE_NAME_BOZZA,
		//		Cost.CANALE_SELLIN, Cost.FAMIGLIA, Cost.MR01);
		Trattativa__c theTrattativa;
		theTrattativa = TestMethod_Data.createTrattativaGeneric('03', Cost.CANALE_SELLIN,
														Cost.FAMIGLIA, Cost.NEGOZIAZIONE_01, 'MR01', acc,'23');//bicswitchon passo motivo spesa

        theTrattativa.ownerId= u.Id;
        //theTrattativa.Name='Test OPPTY 01';
        theTrattativa.Cliente__c = acc.Id;
        /* theTrattativa.Z_Val_Year_Dal__c=String.valueOf(dtFuture.year());
        theTrattativa.Z_Val_Year_Al__c=String.valueOf(dtFuture.year());
        theTrattativa.Z_Val_Month_Dal__c='01';
        theTrattativa.Z_Val_Month_Al__c='12';
        theTrattativa.CloseDate=dtFuture;
        theTrattativa.Z_Fatturato_Target__c = 1000;
        theTrattativa.z_Flag_OneShot__c= false;
        theTrattativa.Z_Sede_Invio_Materiale_Omaggio__c=acc.Id;
        theTrattativa.Z_InsFattCompl__c = false;
        theTrattativa.Z_Approv_scost1__c = false;
        theTrattativa.Z_Last_Per_Scost__c = 0;
        theTrattativa.Z_Tipo_MDN__c = 'mio tipo MDN'; */
		theTrattativa.Anno_Dal__c=String.valueOf(dtFuture.year());
        theTrattativa.Anno_Al__c=String.valueOf(dtFuture.year());
        theTrattativa.Mese_Dal__c='01';
        theTrattativa.Mese_Al__c='12';
        //theTrattativa.CloseDate=dtFuture;
        //theTrattativa.Fatturato_Target__c = 1000;
        //theTrattativa.TrattativaOneShot__c= false; BICSWITCHON , il flag non verrà più utilizzato
        theTrattativa.Sede_Invio_MO_NC__c=acc.Id;
        theTrattativa.Fatturato_Completato__c = false;
        theTrattativa.Z_Approv_scost1__c = false;
        theTrattativa.UltimoPeriodoScostamento__c = 0;
        theTrattativa.Tipo_Trattativa__c = '06';
        update theTrattativa;
        Test.startTest();

		system.debug('theTrattativa1: '+theTrattativa);
        Map<Id,String> mapOptyError = new Map<Id,String>();
        //GestioneScost1Tratt.Soglia1Superata(theTrattativa);
        GestioneScost1Tratt.Soglia1Superata(new Map<Id,Trattativa__c>{theTrattativa.Id=>theTrattativa},
                                            mapOptyError);

        theTrattativa=[SELECT Id, Tipo_Trattativa__c, Famiglia_Articolo__c, Modalita_Recupero__c, Canale__c, Descrizione__c,
						Cliente__c, Anno_Dal__c, Anno_Al__c, Mese_Al__c, Mese_Dal__c, RecordTypeId, OwnerId, /*TrattativaOneShot__c, BICSWITCHON , il flag non verrà più utilizzato*/
						Sede_Invio_MO_NC__c, Fatturato_Completato__c, Z_Approv_scost1__c, UltimoPeriodoScostamento__c
						FROM Trattativa__c WHERE id=:theTrattativa.Id];/* Fase__c */

        theTrattativa.OwnerId=Userinfo.getUserId();
        theTrattativa.Approvatore_MKO1__c=Userinfo.getUserId();
		theTrattativa.Approvatore_1__c=null;
        update theTrattativa;
		system.debug('theTrattativa2: '+theTrattativa);
        //GestioneScost1Tratt.Soglia1Superata(theTrattativa);
        GestioneScost1Tratt.Soglia1Superata(new Map<Id,Trattativa__c>{theTrattativa.Id=>theTrattativa},
                                             mapOptyError);


		User uCoordina = [SELECT Id, Z_Coordinatore__c FROM User WHERE Id=:theTrattativa.OwnerId];
		if(uCoordina.Z_Coordinatore__c == null) {
			User us = TestMethod_Data.createUser();
			us.ProfileId = Userinfo.getProfileId();
			system.runAs(us){
				//Crea Coordinatore
				Profile theProfile = [SELECT Id FROM profile WHERE Name = 'Amministratore del sistema' OR Name = 'System Administrator' LIMIT 1];
				User newUser = TestMethod_Data.createUser();
				newUser.ProfileId= theProfile.Id;
				insert newUser;
				uCoordina.Z_Coordinatore__c = newUser.Id;
				UserRole cooRole = new UserRole(name='Coo'+(Math.random()*10000));
				insert cooRole;
				newUser.UserRoleId = cooRole.Id;
				update uCoordina;
			}
		}

		try {
        	GestioneScost1Tratt.Soglia1Superata(new Map<Id,Trattativa__c>{theTrattativa.Id=>theTrattativa}, mapOptyError);
		}
        catch(Exception e){
            system.debug('Catch Exception Test: '+e);
        }

        Test.stopTest();
	}

}