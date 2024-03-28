@isTest
public class Test_ApprovazioneCliente {
	
	static final String CLASS_NAME = Test_ApprovazioneCliente.class.getName();
	
	static testMethod void Approvazione_Cliente(){
		
		Test.startTest();
		
		Account acc = getAccount()[0];
		acc.Z_Flag_Indirizzo_Fatturazione__c = false;
		update acc;
		
		//Provo a richiamare la richiesta di approvazione senza avere nulla da approvare
		Approvazione_Cliente.ApproveAcc(acc.Id);
		
		//Creo una destinazione merce
		Z_Destinazioni_Merce__c destMerce = TestMethod_Data.createDestinazioni_Merce();
		destMerce.Account__c = acc.Id;
		insert destMerce;
		
		//Inoltro la richiesta di approvazione
		try{
			Approvazione_Cliente.ApproveAcc(acc.Id);
		}catch(Exception exc){
		}
		
		//Copro la parte rimanente della classe, avendo già mandato in approvazione il cliente
		try{
			Approvazione_Cliente.ApproveAcc(acc.Id);
		}catch(Exception exc){
		}
		
		Test.stopTest();
	}
	
	static testMethod void Approvazione_Cliente2(){
		
		Test.startTest();
		
		Account acc = getAccount()[0];
		
		//Provo a richiamare la richiesta di approvazione senza avere nulla da approvare
		try{
			Approvazione_Cliente.ApproveAcc(acc.Id);
		}catch(Exception exc){
		}
		
		//Creo una destinazione merce
		Z_Destinazioni_Merce__c destMerce = TestMethod_Data.createDestinazioni_Merce();
		destMerce.Account__c = acc.Id;
		insert destMerce;
		
		List<Z_Destinazioni_Merce__c> dmList = new  List<Z_Destinazioni_Merce__c>();
		dmList.add(destMerce);
		
		List<Z_Richiesta_Sconti_GG__c> lRscList = new List<Z_Richiesta_Sconti_GG__c>();
		lRscList.add(new Z_Richiesta_Sconti_GG__c (Z_AccountId__c=acc.Id,Z_Canale_Vendita__c='GG'));
		insert lRscList;
		
		Approvazione_Cliente.setCanaleVendita(acc,dmList,lRscList);
		
		String ruoli = 'AMM,CIT-M1';
		Set<Id> setIdRole = new Set<Id>();
		Approvazione_Cliente.recuperaRuoli(ruoli,setIdRole);
		
		Test.stopTest();
	}
	
	static testMethod void testMultiDestMerce(){
		
		Test.startTest();
		
		Account acc = getAccount()[0];
		
		List<PicklistEntry> listPE = TestMethod_Data.getPicklistEntryByField(Z_Destinazioni_Merce__c.Z_DM_TIPO_CLIENTE__c);
		
		Z_Destinazioni_Merce__c destMerce;
		List<Z_Destinazioni_Merce__c> listDM = new List<Z_Destinazioni_Merce__c>();
		
		//Creo una destinazione merce
		for(integer i=0; i<3; i++){
			
			destMerce						= TestMethod_Data.createDestinazioni_Merce();
			destMerce.Account__c			= acc.Id;
			destMerce.Z_DM_TIPO_CLIENTE__c	= listPE[i].getValue();
			listDM.add(destMerce);
		}
		insert listDM;
		
		try{
			Approvazione_Cliente.ApproveAcc(acc.Id);
		}catch(Exception exc){
		}
		
		Test.stopTest();
	}
	
	static testMethod void testMultiDestApprovMissing(){
		
		Test.startTest();
		
		Account acc = getAccount()[0];
		
		List<PicklistEntry> listPE = TestMethod_Data.getPicklistEntryByField(Z_Destinazioni_Merce__c.Z_DM_TIPO_CLIENTE__c);
		
		Z_Destinazioni_Merce__c destMerce;
		List<Z_Destinazioni_Merce__c> listDM = new List<Z_Destinazioni_Merce__c>();
		
		//Creo una destinazione merce
		for(integer i=0; i<1; i++){
			
			destMerce						= TestMethod_Data.createDestinazioni_Merce();
			destMerce.Account__c			= acc.Id;
			destMerce.Z_DM_TIPO_CLIENTE__c	= listPE[i].getValue();
			listDM.add(destMerce);
		}
		insert listDM;
		
		try{
			Approvazione_Cliente.ApproveAcc(acc.Id);
		}catch(Exception exc){
		}
		
		Test.stopTest();
	}
	
	static testMethod void testMultiDestApprovOmaggio(){
		
		Test.startTest();
		
		Account acc = getAccount()[0];
		
		List<PicklistEntry> listPE = TestMethod_Data.getPicklistEntryByField(Z_Destinazioni_Merce__c.Z_DM_TIPO_CLIENTE__c);
		
		Z_Destinazioni_Merce__c destMerce;
		List<Z_Destinazioni_Merce__c> listDM = new List<Z_Destinazioni_Merce__c>();
		
		//Creo una destinazione merce
		for(integer i=0; i<1; i++){
			
			destMerce						= TestMethod_Data.createDestinazioni_Merce();
			destMerce.Account__c			= acc.Id;
			destMerce.Z_DM_TIPO_CLIENTE__c	= Cost.TipoClienteDM_OMAGGIO;
			listDM.add(destMerce);
		}
		insert listDM;
		
		try{
			Approvazione_Cliente.ApproveAcc(acc.Id);
		}catch(Exception exc){
		}
		
		Test.stopTest();
	}
	
	static testMethod void testMultiDestApprovArea(){
		
		Test.startTest();
		
		Account acc = getAccount()[0];
		
		List<PicklistEntry> listPE = TestMethod_Data.getPicklistEntryByField(Z_Destinazioni_Merce__c.Z_DM_TIPO_CLIENTE__c);
		
		Z_Destinazioni_Merce__c destMerce;
		List<Z_Destinazioni_Merce__c> listDM = new List<Z_Destinazioni_Merce__c>();
		
		//Creo una destinazione merce
		for(integer i=0; i<1; i++){
			
			destMerce						= TestMethod_Data.createDestinazioni_Merce();
			destMerce.Account__c			= acc.Id;
			destMerce.Z_DM_TIPO_CLIENTE__c	= Cost.TipoClienteDM_GG;
			listDM.add(destMerce);
		}
		insert listDM;
		
		List<Account> listAcc = [SELECT	Id, Z_MacroArea__c
								FROM	Account
								WHERE	Id=:acc.Id];
		String macroArea = listAcc[0].Z_MacroArea__c;
		system.debug('### '+CLASS_NAME+'.testMultiDestApprovArea macroArea '+macroArea);
		
		try{
			Approvazione_Cliente.ApproveAcc(acc.Id);
		}catch(Exception exc){
		}
		
		Test.stopTest();
	}
	
	static testMethod void testModificaCondizPagam(){
		
		Test.startTest();
		
		Account acc = getAccount()[0];
		
		List<PicklistEntry> listPE = TestMethod_Data.getPicklistEntryByField(Z_Destinazioni_Merce__c.Z_DM_TIPO_CLIENTE__c);
		
		Z_Destinazioni_Merce__c destMerce;
		List<Z_Destinazioni_Merce__c> listDM = new List<Z_Destinazioni_Merce__c>();
		
		//Creo una destinazione merce
		for(integer i=0; i<1; i++){
			
			destMerce						= TestMethod_Data.createDestinazioni_Merce();
			destMerce.Account__c			= acc.Id;
			destMerce.Z_DM_TIPO_CLIENTE__c	= Cost.TipoClienteDM_GG;
			listDM.add(destMerce);
		}
		insert listDM;
		
		//Creazione macrofamiglie
		List<PicklistEntry> listPE_MF = TestMethod_Data.getPicklistEntryByField(Z_Macrofamiglia_Fatturata__c.Z_Macrofamiglia__c);
		List<PicklistEntry> listPE_CP = TestMethod_Data.getPicklistEntryByField(Z_Macrofamiglia_Fatturata__c.Z_Condizioni_Pagamento__c);
		
		List<Z_Macrofamiglia_Fatturata__c> listMF = new List<Z_Macrofamiglia_Fatturata__c>();
		Z_Macrofamiglia_Fatturata__c mf;
		for(integer i=0; i<3; i++){
			
			mf								= TestMethod_Data.createMacrofamigliaFatturata(acc, listPE_MF[i].getValue());
			mf.Z_Condizioni_Pagamento__c	= listPE_CP[i].getValue();
			listMF.add(mf);
		}
		insert listMF;
		//
		
		List<Account> listAcc = [SELECT	Id, Z_MacroArea__c
									FROM	Account
									WHERE	Id=:acc.Id];
		String macroArea = listAcc[0].Z_MacroArea__c;
		system.debug('### '+CLASS_NAME+'.testMultiDestApprovArea macroArea '+macroArea);
		
		try{
			Approvazione_Cliente.ApproveAcc(acc.Id);
		}catch(Exception exc){
		}
		
		//Variazione condizioni pagamento macrofamiglie
		for(integer i=0; i<3; i++){
			
			listMF[i].CondizPagamOrig__c =  listPE_CP[i+1].getValue();
		}
		update listMF;
		//
		
		//Simulazione approvazione Daf Intro per valorizzazione campo CondizPagamMsg__c
		update new Account(Id			= acc.Id,
							FaseWEA__c	= Cost.faseWEA_DafIntroApprov);
		//
		
		Account accCheck = getAccount()[0];
		system.assert(String.isNotBlank(accCheck.CondizPagamMsg__c));
		
		Test.stopTest();
	}
	
	static testMethod void testCheckFasiWEA(){
		
		Test.startTest();
		
		Account acc = getAccount()[0];
		
		List<PicklistEntry> listPE = TestMethod_Data.getPicklistEntryByField(Z_Destinazioni_Merce__c.Z_DM_TIPO_CLIENTE__c);
		
		Z_Destinazioni_Merce__c destMerce;
		List<Z_Destinazioni_Merce__c> listDM = new List<Z_Destinazioni_Merce__c>();
		
		//Creo una destinazione merce
		for(integer i=0; i<1; i++){
			
			destMerce						= TestMethod_Data.createDestinazioni_Merce();
			destMerce.Account__c			= acc.Id;
			destMerce.Z_DM_TIPO_CLIENTE__c	= Cost.TipoClienteDM_GG;
			listDM.add(destMerce);
		}
		insert listDM;
		
		//Creazione macrofamiglie
		List<PicklistEntry> listPE_MF = TestMethod_Data.getPicklistEntryByField(Z_Macrofamiglia_Fatturata__c.Z_Macrofamiglia__c);
		List<PicklistEntry> listPE_CP = TestMethod_Data.getPicklistEntryByField(Z_Macrofamiglia_Fatturata__c.Z_Condizioni_Pagamento__c);
		
		List<Z_Macrofamiglia_Fatturata__c> listMF = new List<Z_Macrofamiglia_Fatturata__c>();
		Z_Macrofamiglia_Fatturata__c mf;
		for(integer i=0; i<3; i++){
			
			mf								= TestMethod_Data.createMacrofamigliaFatturata(acc, listPE_MF[i].getValue());
			mf.Z_Condizioni_Pagamento__c	= listPE_CP[i].getValue();
			listMF.add(mf);
		}
		insert listMF;
		//
		
		List<Account> listAcc = [SELECT	Id, Z_MacroArea__c
								FROM	Account
								WHERE	Id=:acc.Id];
		String macroArea = listAcc[0].Z_MacroArea__c;
		system.debug('### '+CLASS_NAME+'.testMultiDestApprovArea macroArea '+macroArea);
		
		try{
			Approvazione_Cliente.ApproveAcc(acc.Id);
		}catch(Exception exc){
		}
		
		//Simulazione approvazione Daf--
		update new Account(Id			= acc.Id,
							FaseWEA__c	= Cost.faseWEA_DafMinusApprov);
		//
		
		Test.stopTest();
	}
	
	static testMethod void testMultiDestApprovAreaInvalid(){
		
		Test.startTest();
		
		Account acc = getAccount()[0];
		
		List<PicklistEntry> listPE = TestMethod_Data.getPicklistEntryByField(Z_Destinazioni_Merce__c.Z_DM_TIPO_CLIENTE__c);
		
		Z_Destinazioni_Merce__c destMerce;
		List<Z_Destinazioni_Merce__c> listDM = new List<Z_Destinazioni_Merce__c>();
		
		//Creo una destinazione merce
		for(integer i=0; i<1; i++){
			
			destMerce						= TestMethod_Data.createDestinazioni_Merce();
			destMerce.Account__c			= acc.Id;
			destMerce.Z_DM_TIPO_CLIENTE__c	= Cost.TipoClienteDM_GG;
			listDM.add(destMerce);
		}
		insert listDM;
		
		GestioneParcoClienti__c gpcCS				= TestMethod_Data.createGestParcoCliCS();
		gpcCS.flag_disattiva_trigger_e_reg_conv__c	= true;
		
		system.runAs(new User(Id=UserInfo.getUserId())){
			insert gpcCS;
		}
		
		List<PicklistEntry> listPEMacroArea = TestMethod_Data.getPicklistEntryByField(Account.Z_MacroArea__c);
		
		List<Account> listAcc = [SELECT	Id, Z_MacroArea__c
								FROM	Account
								WHERE	Id=:acc.Id];
		update new Account(	Id				= listAcc[0].Id,
							Z_MacroArea__c	= listPEMacroArea[0].getValue());
		
		try{
			Approvazione_Cliente.ApproveAcc(acc.Id);
		}catch(Exception exc){
		}
		
		Test.stopTest();
	}
	
	public static List<Account> getAccount(){
		
		return [SELECT	id, CondizPagamMsg__c
				FROM	Account];
	}
	
	@TestSetup
	static void generateData(){
		
		Test_Account.generateData();
		
		//Creo un account e lo associo al tipo record "Anagarafica WEA"
		Account acc					= TestMethod_Data.createAccount();
		RecordType recType_AnagWEA	= TestMethod_Data.getRecType_AnagWEA();
		acc.RecordTypeId			= recType_AnagWEA.Id;
		
		acc.Z_Ragione_Sociale_Fatturazione__c	= 'xxx';
		acc.Z_Indirizzo_Fatturazione__c			= 'yyy';
		acc.Z_CAP_Fatturazione__c				= '123';
		acc.Z_Localita_Fatturazione__c			= 'www';
		acc.Z_Provincia_Fatturazione__c			= 'VA';
		acc.Z_Partita_IVA_Fatturazione__c		= '890';
		acc.Z_Macrocategoria_BT__c				= Cost.MACROCAT_GG;
		acc.Z_MacroCat__c						= Cost.MACROCAT_GG;
		acc.Z_Categoria_BT__c					= 'GG - GROSSISTI CLASSIFICATI';
		acc.KYC_FatturatoPotenziale__c			= 1;
		acc.Z_Flag_Indirizzo_Fatturazione__c	= true;
		acc.ADSF__Validation_Status__c			= 'Validated';
		acc.ApprovatoreAreaAmministrazione__c	= UserInfo.getUserId();
		insert acc;
		
		UserPermission__c up = TestMethod_Data.createUserPermissionCS();
		up.Anagrafica_WEA_IT__c		= true;
		up.Anagrafica_WEA_Estero__c = true;
		insert up;
	}
}