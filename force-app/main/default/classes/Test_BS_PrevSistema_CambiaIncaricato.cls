@isTest
public class Test_BS_PrevSistema_CambiaIncaricato {
	static testMethod void TestPrevSistema_Unit1() {
		//Crea preventivisti
		List<Z_Preventivista__c> lstPreventivisti = TestMethod_Data.createCodeEntiPrev(new List<String> {'Generico',Cost.RP_SISTEMA_QUADRI});
		lstPreventivisti[0].Name='Richiedente';
		lstPreventivisti[1].Name='Ente Preventivatore';
		// lstPreventivisti[0].Z_Area__c = 'M1';
		// lstPreventivisti[1].Z_Area__c = 'M1';
		// lstPreventivisti[0].Z_Region__c = 'M1';//R02
		// lstPreventivisti[1].Z_Region__c = 'M1';//R02
		insert lstPreventivisti;
        system.debug('TestPrevSistema_Unit1::lstPreventivisti: '+lstPreventivisti);

		// Z_Nazione__c nazione = TestMethod_data.createNazione();
		// insert nazione;

		// Z_Codice_Oggetto__c codObject = new Z_Codice_Oggetto__c(Z_Ultimo_Utilizzato__c=1, Z_Oggetto__c = Cost.OGGETTO_CLIENTE);
		// insert codObject;

		// Codice_Servizi__c custSet = TestMethod_data.createCodiceServiziCustomSetting();
		// insert custSet;

		// Account acc = TestMethod_Data.createAccount();
		// acc.Z_MacroArea__c = 'M1';
		// acc.Name='ACC for creaProg';
		// acc.Z_Macrocategoria_BT__c=Cost.MACROCAT_GG;
		// acc.Z_MacroCat__c=Cost.MACROCAT_GG;
		// acc.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';
		// insert acc;

		//Nuovo Utente Admin
		User utente = TestMethod_Data.createUser();
		utente.ProfileId = TestMethod_Data.getProfileByName('Amministratore del sistema').Id;
		insert utente;

		//Crea Preventivo
		Z_Offerta__c thePrev = TestMethod_Data.createPreventivoOptyListino();
		// thePrev.Z_Area__c='M1';
		thePrev.Z_Tipo__c = Cost.RP_SISTEMA_QUADRI;
		thePrev.Z_Preventivista__c = utente.Id;
		thePrev.Z_Code_Preventivazione__c = lstPreventivisti[1].Id;
		insert thePrev;
        system.debug('TestPrevSistema_Unit1::thePrev: '+thePrev);

		Z_WorkflowCoda__c wfCoda = TestMethod_Data.createWorkflowCoda('wfCoda',
				lstPreventivisti[1].Id /*Richiedente*/, lstPreventivisti[0].Id /*Ente*/);
		wfCoda.Z_MostraPreventivista__c = true;
		insert wfCoda;

        Test.startTest();
		thePrev = BS_PrevSistema_CambiaIncaricato.getPs(thePrev.Id);

		try {
			Map<String,String> mapInc = BS_PrevSistema_CambiaIncaricato.getInc(thePrev);
		}
		catch (AuraHandledException e) {
			system.debug('Catch AuraHandledException Test: '+e);
		}
        catch(Exception e){
            system.debug('Catch Exception Test: '+e);
        }
		
		//Custom setting Offerta
		insert new Offerta__c(Z_CodaRichiedente__c='Richiedente', Z_CodaPreventivista__c='Ente Preventivatore');
		Map<String,String> mapInc = BS_PrevSistema_CambiaIncaricato.getInc(thePrev);
		
		try {
			thePrev = BS_PrevSistema_CambiaIncaricato.getPs('ninjaId');//Catch
		}
		catch (AuraHandledException e) {
			system.debug('Catch AuraHandledException Test: '+e);
		}
        catch(Exception e){
            system.debug('Catch Exception Test: '+e);
        }
		
		try {
			String theRet = BS_PrevSistema_CambiaIncaricato.CambiaPreventivista(thePrev, true, 'Richiedente');
			theRet = BS_PrevSistema_CambiaIncaricato.CambiaPreventivista(thePrev, false, 'Richiedente');
			theRet = BS_PrevSistema_CambiaIncaricato.CambiaPreventivista(thePrev, false, 'Preventivista');
			theRet = BS_PrevSistema_CambiaIncaricato.CambiaPreventivista(thePrev, false, 'Ente Preventivatore');
		}
		catch (AuraHandledException e) {
			system.debug('Catch AuraHandledException Test: '+e);
		}
        catch(Exception e){
            system.debug('Catch Exception Test: '+e);
        }
	}

	static testMethod void TestPrevSistema_Unit2() {
		List<Z_Preventivista__c> lstPreventivisti = TestMethod_Data.createCodeEntiPrev(new List<String> {'Generico',Cost.RP_SISTEMA_QUADRI});
		lstPreventivisti[0].Name='Ente Preventivatore';
		lstPreventivisti[1].Name='Richiedente';
		// lstPreventivisti[0].Z_Area__c = 'M1';
		// lstPreventivisti[1].Z_Area__c = 'M1';
		// lstPreventivisti[0].Z_Region__c = 'M1';
		// lstPreventivisti[1].Z_Region__c = 'M1';
		insert lstPreventivisti;
        system.debug('TestPrevSistema_Unit1::lstPreventivisti: '+lstPreventivisti);

		// Z_Nazione__c nazione = TestMethod_data.createNazione();
		// insert nazione;

		// Z_Codice_Oggetto__c codObject = new Z_Codice_Oggetto__c(Z_Ultimo_Utilizzato__c=1, Z_Oggetto__c = Cost.OGGETTO_CLIENTE);
		// insert codObject;

		// Codice_Servizi__c custSet = TestMethod_data.createCodiceServiziCustomSetting();
		// insert custSet;

		// Account acc = TestMethod_Data.createAccount();
		// acc.Z_MacroArea__c = 'M1';
		// acc.Name='ACC for creaProg';
		// acc.Z_Macrocategoria_BT__c=Cost.MACROCAT_GG;
		// acc.Z_MacroCat__c=Cost.MACROCAT_GG;
		// acc.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';
		// insert acc;

		User utente = TestMethod_Data.createUser();
		utente.ProfileId = TestMethod_Data.getProfileByName('Amministratore del sistema').Id;
		insert utente;

		Z_Offerta__c thePrev = TestMethod_Data.createPreventivoOptyListino();
		// thePrev.Z_Area__c='M1';
		thePrev.Z_Tipo__c = Cost.RP_SISTEMA_QUADRI;
		thePrev.Z_Preventivista__c = utente.Id;
		thePrev.Z_Code_Preventivazione__c = lstPreventivisti[1].Id;
        system.debug('TestPrevSistema_Unit2::thePrev: '+thePrev);
        system.debug('TestPrevSistema_Unit2::lstPreventivisti: '+lstPreventivisti[1]);
		insert thePrev;

        system.debug('TestPrevSistema_Unit2::thePrev: '+thePrev);

		Z_WorkflowCoda__c wfCoda = TestMethod_Data.createWorkflowCoda('wfCoda',
				lstPreventivisti[1].Id /*Richiedente*/, lstPreventivisti[0].Id /*Ente*/);
		insert wfCoda;

		//Custom setting Offerta
		insert new Offerta__c(Z_CodaRichiedente__c='Richiedente', Z_CodaPreventivista__c='Ente Preventivatore');

        Test.startTest();
		thePrev = BS_PrevSistema_CambiaIncaricato.getPs(thePrev.Id);

		try {
			Map<String,String> mapInc = BS_PrevSistema_CambiaIncaricato.getInc(thePrev);
		}
		catch (AuraHandledException e) {
			system.debug('Catch AuraHandledException Test: '+e);
		}
        catch(Exception e){
            system.debug('Catch Exception Test: '+e);
        }
	}
}