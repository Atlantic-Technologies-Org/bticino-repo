/*
* 1) GeneraFattureCC
* 2) FatturaCCEditor
* 3) FatturaCC_Handler
* 4) CustSettingFattCC
*/

@IsTest
private class Test_FatturatoCC {

	static testMethod void GestioneFattureCC(){
		Date dtToday = Date.today();
		Integer iMonth = dtToday.month();
		Integer iYear = dtToday.year();

		Test.startTest();
		
		PageReference pageRef = Page.GeneraFattureCC;
		Test.setCurrentPage(pageRef);

		GeneraFattureCC generaFattureCCTest = new GeneraFattureCC(new ApexPages.StandardController(new Z_FatturaCC__c()));
		generaFattureCCTest.isTest = true;
		generaFattureCCTest.getPreviousYears();
		
		//Copro il caso di un'eccezione
		generaFattureCCTest.generaFattureCC();
		
		//Specifico il periodo di estrazione della fattura
		generaFattureCCTest.selectedMonth = iMonth<10? ('0'+ iMonth) : (''+iMonth);
		generaFattureCCTest.selectedYear = ''+iYear;
		
		generaFattureCCTest.generaFattureCC();

		FatturaCC_Handler.ApproveFattCC(generaFattureCCTest.fattCC.Id);

		//Richiamo di proposito il metodo un'altra volta per coprire il caso dello stato<>'Aperto'
		FatturaCC_Handler.ApproveFattCC(generaFattureCCTest.fattCC.Id);

		//Richiamo il metodo con un id nullo
		FatturaCC_Handler.ApproveFattCC(null);

		Test.stopTest();
	}

	@IsTest
	public static void testFatturaCCEditor(){
		GeneraFattureCC generaFattureCCTest = new GeneraFattureCC(new ApexPages.StandardController(new Z_FatturaCC__c()));
		generaFattureCCTest.isTest = true;
		generaFattureCCTest.generaFattureCC();
		PageReference pageRef = Page.FatturaCCEditor;
		Test.setCurrentPage(pageRef);
		FatturaCCEditor fatturaCCEdit = new FatturaCCEditor(new ApexPages.StandardController(generaFattureCCTest.fattCC));
		fatturaCCEdit.Cancel();
		fatturaCCEdit.QuickSave();
		fatturaCCEdit.Save();
	}

	@IsTest
	public static void testCustSettingFattCC(){
		PageReference pageRef = Page.CustSettingFattCC;
		Test.setCurrentPage(pageRef);
		Test.startTest();

		CustSettingFattCC CustSettingFattCCTest = new CustSettingFattCC();
		CustSettingFattCCTest.cancel();
		CustSettingFattCCTest.save();

		Test.stopTest();
	}

	@TestSetup
	static void generateData(){
		
		User userFake = TestMethod_Data.createUser();
        userFake.ProfileId = UserInfo.getProfileId();
		insert userFake;

		//Recupero i tipi record per l'oggetto Z_Caso_Costi__c
		Map<Id,RecordType> MapRTCostiCosti = new Map<Id,RecordType>(
		[SELECT Id,DeveloperName FROM RecordType
				WHERE SobjectType='Z_Caso_Costi__c' AND
						DeveloperName IN (:Cost.RT_CasoCosti_TarifTkt_DevName,
								:Cost.RT_CasoCosti_VocSpes_DevName)]);

		Id idRT_TariffaTicket, idRT_VoceSpesa;
		for(RecordType rt: MapRTCostiCosti.values()) {
			if (rt.DeveloperName == Cost.RT_CasoCosti_TarifTkt_DevName) {
				idRT_TariffaTicket = rt.Id;
			} else if (rt.DeveloperName == Cost.RT_CasoCosti_VocSpes_DevName){
				idRT_VoceSpesa = rt.Id;
			}
		}

		CostiCC__c ccc1 = new CostiCC__c(NumOrdine__c = 'my number',
				RT_TariffaTicket__c = idRT_TariffaTicket,
				RT_VoceSpesa__c = idRT_VoceSpesa,
				SetupOwnerId=UserInfo.getOrganizationId()
		);
		insert ccc1;

		CostiCC__c ccc2 = new CostiCC__c(
				isBackOffice__c = true,
				SetupOwnerId = userFake.Id
		);
		insert ccc2;

		Z_Caso_Costi__c casoCosto1 = new Z_Caso_Costi__c(Z_CostiTicket_CodSocieta__c='BT',Z_CostoTicket_Descrizione__c='Traffico',
				Z_InsQta__c=Cost.InsertManuale, Z_InsTotale__c='Calcolato',
				Z_CostiTicket_Valore__c=5,Z_TipoTariffa__c = 'Infrastrutture',
				RecordTypeId = idRT_VoceSpesa);
		insert casoCosto1;

		Z_Caso_Costi__c casoCosto2 = new Z_Caso_Costi__c(Z_CostiTicket_CodSocieta__c='BT',Z_CostoTicket_Descrizione__c='Ticket Tariffa',
				Z_InsQta__c=Cost.InsertManuale, Z_InsTotale__c='Calcolato',
				Z_CostiTicket_Valore__c=5,Z_TipoTariffa__c = 'Ticket',
				RecordTypeId = idRT_TariffaTicket);
		insert casoCosto2;

		Casi__c casoCustom1 = TestMethod_Data.createCasiCustomSetting();
		insert casoCustom1;

		Z_Caso_CostoOggetto__c zCasoCostoOggetto1 = TestMethod_Data.createCasoCostoOggetto(casoCosto1.Id, 'Analogico');
		Z_Caso_CostoOggetto__c zCasoCostoOggetto2 = TestMethod_Data.createCasoCostoOggetto(casoCosto2.Id, 'E-store');
		Z_Caso_CostoOggetto__c zCasoCostoOggetto3 = TestMethod_Data.createCasoCostoOggetto(casoCosto2.Id, 'Btnet');

        List<Z_Caso_CostoOggetto__c> listCasoCostoOggetto = new List<Z_Caso_CostoOggetto__c>();
        listCasoCostoOggetto.add(zCasoCostoOggetto1);
        listCasoCostoOggetto.add(zCasoCostoOggetto2);
        listCasoCostoOggetto.add(zCasoCostoOggetto3);
		insert listCasoCostoOggetto;

        List<Case> listCases = new List<Case>();
        Case case1 = TestMethod_Data.createCase();
        case1.Z_Riga_FatturaCC_DTL__c = null;
        case1.Z_Tariffa_Tkt__c = 'Traffico';
        case1.Origin = 'Internet';
        case1.Status = 'Chiuso';
        case1.Z_Caso_Oggetto__c = 'Analogico';

        Case case2 = TestMethod_Data.createCase();
        case2.Z_Riga_FatturaCC_DTL__c = null;
        case2.Z_Tariffa_Tkt__c = 'Ticket Tariffa';
        case2.Origin = 'Internet';
        case2.Status = 'Chiuso';
        case2.Z_Caso_Oggetto__c = 'Btnet';

        Case case3 = TestMethod_Data.createCase();
        case3.Z_Riga_FatturaCC_DTL__c = null;
        case3.Z_Tariffa_Tkt__c = 'Ticket Tariffa';
        case3.Origin = 'Internet';
        case3.Status = 'Chiuso';
        case3.Z_Caso_Oggetto__c = 'Btnet';
        case3.OwnerId = userFake.Id;

        listCases.add(case1);
        listCases.add(case2);
        listCases.add(case3);
        insert listCases;
	}

}