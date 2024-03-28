@isTest
public class Test_Account_New {

    static List<Z_Cap__c> getCaps(){
    
        return  [SELECT id, Name, Z_Localit__c, Z_provincia__c
                FROM    Z_Cap__c];
    }
    
    //Copre trigger Account_BU_Disattiva_Cliente per la parte degli interventi
    static testMethod void Test_DisattivaCliente_ModInterv(){

        Test.startTest();

        Z_CAP__c cap = getCaps()[0];

        //Creazione cliente installatore
        Account accCAT = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        accCAT.Name = 'accCAT';
        accCAT.Z_Macrocategoria__c = Cost.MACROCAT_CAT;
        insert accCAT;

        WFCAFGUtilities.stop = false;

        Contact conCAT  = TestMethod_Data.creaContact();
        conCAT.AccountId = accCAT.Id;
        insert conCAT;
        WFCAFGUtilities.stop = false;

        Id profId=Test_CreazioneIntervento.getProfileResponsabile_CAT().Id;

        User catUser        = TestMethod_Data.createUser();
        catUser.UserName    = 'TestUser'+System.currentTimeMillis()+'@test.com';
        catUser.ProfileId   = profId;
        catUser.ContactId   = conCAT.Id;
        catUser.Z_CAT_Titolare__c=true;

        List<Z_Intervento__c> listModInt= new List<Z_Intervento__c>();
        system.runAs(catUser){

            Z_Intervento__c modInt;
            for(integer i=0;i<2;i++){
                //Creo un modulo intervento sull'account
                modInt = Test_CreazioneIntervento.creaIntervento();
                modInt.Z_Installatore__c = accCat.Id;
                if(i==1)
                    modInt.Z_Num_Intervento_Man__c =''+System.currentTimeMillis();
                listModInt.add(modInt);
            }
            insert listModInt;

        }

        try{
            WFCAFGUtilities.stop = false;
            // Disattivo il cliente senza successo perché ci sono moduli NON prefatturati
            update new Account(id=accCat.Id,
                               Z_Stato_Cliente__c = Cost.cliNonAttivo);
        }catch(Exception e){}

        Test.stopTest();
    }

	//Copre trigger Account_BU_Disattiva_Cliente per la parte degli ODS
    static testMethod void Test_DisattivaCliente_ODS(){
    
        Z_CAP__c cap = getCaps()[0];

        //Creazione cliente installatore
        Account accInst = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert accInst;

        //Creazione cliente finale
        Account accFin = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert accFin;
        Test.startTest();
        //Creazione contatto
		Contact con		= TestMethod_Data.creaContact();
		con.AccountId 	= accInst.Id;
		insert con;

        //Creazione ODS da eCommerce
        Z_OrdineServizio__c ods = TestMethod_Data.createODS(accInst, 'my type');
        ods.Z_Richiesta_Fatturazione__c = true;
        insert ods;

        try{
            WFCAFGUtilities.stop = false;
            // Disattivo il cliente senza successo perché ci sono ODS in stato diverso da anullato/chiuso
            update new Account(id=accInst.Id,
                               Z_Stato_Cliente__c = Cost.cliNonAttivo);
        }catch(Exception e){}

        Test.stopTest();
    }

    //Copre trigger Account_BU_Disattiva_Cliente per la parte di riattivazione del cliente
    static testMethod void Test_DisattivaCliente_Riattiva(){
    
        Z_CAP__c cap = getCaps()[0];

        //Creazione cliente installatore NON fatturabile
        Account accInst = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        accInst.Z_Stato_Fatt__c = true;
        insert accInst;

        WFCAFGUtilities.stop = false;
        // Disattivo il cliente
        update new Account(id=accInst.Id,
                           Z_Stato_Cliente__c = Cost.cliNonAttivo);
        Test.startTest();
        WFCAFGUtilities.stop = false;
        //Riattivo il cliente
        update new Account(id=accInst.Id,
                           Z_Stato_Cliente__c = Cost.cliAttivo);


        Test.stopTest();
    }

    //Copre trigger Account_BU_Disattiva_Cliente per la parte delle trattative
    static testMethod void Test_DisattivaCliente_Tratt(){

        Test.startTest();

        Z_CAP__c cap = getCaps()[0];

        //Creazione cliente
        Account accGG = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert accGG;
        Date dtFuture=Date.today();
		dtFuture=dtFuture.addDays(2);

        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);

        //Creazione Trattativa
        Trattativa__c theTrattativa = TestMethod_Data.createTrattativaGenericNOInsert('03', Cost.CANALE_SELLOUT,
                Cost.FAMIGLIA, Cost.NEGOZIAZIONE_08, 'MR01', accGG);
        theTrattativa.GG_Punto_Vendita__c 		= accGG.Id;
        //Le date di validità devono essere nel passato
        theTrattativa.Periodo_Dal__c			= dtFrom;
        theTrattativa.Periodo_Al__c				= dtTo;
        theTrattativa.Motivo_Spesa__c = '07';
        theTrattativa.Sede_Invio_MO_NC__c = accGG.Id;
        Insert theTrattativa;


        try{
            WFCAFGUtilities.stop = false;
            // Disattivo il cliente senza successo perché ci sono trattative non chiuse
            accGG.Z_Stato_Cliente__c ='Non Attivo';
            update accGG;
        }catch(Exception e){}

        Test.stopTest();
    }

    //Copre trigger Account_BU_Disattiva_Cliente per la parte delle trattative
    static testMethod void Test_DisattivaCliente_Opty(){

        Test.startTest();
    
        Z_CAP__c cap = getCaps()[0];

        //Creazione cliente
        Account accGG = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert accGG;

        Date dtFuture=Date.today();
        dtFuture=dtFuture.addDays(2);

        //Creazione Trattativa
        Opportunity oppty07_mo = TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_07, Cost.STAGE_NAME_BOZZA, Cost.CANALE_SELLOUT, Cost.ARTICOLO, Cost.MR01);
        oppty07_mo.Name='Test OPPTY MO';
        oppty07_mo.CloseDate=dtFuture;
        oppty07_mo.Z_Valido_dal__c=Date.today();
        oppty07_mo.Z_Val_al__c=dtFuture;
        oppty07_mo.Z_GGRiferimento__c=accGG.id;
        oppty07_mo.Z_Sede_Invio_Materiale_Omaggio__c=accGG.id;
        oppty07_mo.AccountId=accGG.id;
        oppty07_mo.Z_Tipo_MDN__c='TIPO MDN';
        oppty07_mo.Stagename='Qualifica';
        oppty07_mo.Stato__c = 'Vendita';
        insert oppty07_mo;

        try{
            WFCAFGUtilities.stop = false;
            // Disattivo il cliente senza successo perché ci sono trattative non chiuse
            update new Account(id=accGG.Id,
                    Z_Stato_Cliente__c = Cost.cliNonAttivo);
        }catch(Exception e){}

        Test.stopTest();
    }

    //Copre trigger Account_BU_Disattiva_Cliente per la parte dei casi
    static testMethod void Test_DisattivaCliente_SedeMO(){

        Test.startTest();
    
        Z_CAP__c cap = getCaps()[0];

        //Creazione cliente
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert acc;

        //Creazione cliente finale
        Account accFin = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert accFin;

       	//Impostazione sede MO
       	update new Account(Id=accFin.Id,
                           Z_Sede_MO__c = acc.Id,
                            Z_Flag_SedeOmaggio__c = false /*BICSWT-998*/);

        try{
            WFCAFGUtilities.stop = false;
            // Disattivo il cliente senza successo perché è una sede MO
            update new Account(id=acc.Id,
                               Z_Stato_Cliente__c = Cost.cliNonAttivo);
        }catch(Exception e){}

        Test.stopTest();
    }

    //Copre trigger Account_BU_Disattiva_Cliente per la parte dei casi
    static testMethod void Test_DisattivaCliente_Casi(){

        Test.startTest();
    
        Z_CAP__c cap = getCaps()[0];

        //Creazione cliente
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert acc;

        //Creazione caso
		Case tkt = TestMethod_Data.createCase();
        tkt.AccountId = acc.Id;
		insert tkt;

        try{
            WFCAFGUtilities.stop = false;
            // Disattivo il cliente senza successo perché ci sono trattative non chiuse
            update new Account(id=acc.Id,
                               Z_Stato_Cliente__c = Cost.cliNonAttivo);
        }catch(Exception e){}

        Test.stopTest();
    }

    static String recTypeAnagWEAId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Anagrafica_WEA').getRecordTypeId();

    @isTest
    static void fatPotMaggioreFatLim(){
        Test.startTest();

        User u = [select id from user where id =: Userinfo.getUserId()];

        system.runAs(u){
            delete [select id from GestioneParcoClienti__c];
        }
    
        Z_CAP__c cap = getCaps()[0];

        //Creazione cliente
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert acc;

        acc.RecordTypeId = recTypeAnagWEAId;
        acc.KYC_FatturatoPotenziale__c = 10000000;
        update acc;

        Test.stopTest();
    }

    @isTest
    static void fatPotMinoreFatLim(){
        Test.startTest();

        User u = [select id from user where id =: Userinfo.getUserId()];

        system.runAs(u){
            delete [select id from GestioneParcoClienti__c];
        }
    
        Z_CAP__c cap = getCaps()[0];

        //Creazione cliente
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert acc;

        acc.RecordTypeId = recTypeAnagWEAId;
        acc.KYC_FatturatoPotenziale__c = 0.1;
        update acc;

        Test.stopTest();
    }

    @isTest
    static void faseWeaCheckCLE_appartenenza(){
        Test.startTest();

        system.runAs(new User(id=Userinfo.getUserId())){
            delete [select id from GestioneParcoClienti__c];
        }
    
        Z_CAP__c cap = getCaps()[0];

        //Creazione cliente
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert acc;

        acc.RecordTypeId 				= recTypeAnagWEAId;
        acc.KYC_FatturatoPotenziale__c 	= 0.1;
        acc.Z_AreaAmm__c				='M1';
        acc.CodiceSDI__c				='0000000';
        acc.FaseWEA__c					=AccountHandler.faseWeaCheckCLE;

        try{
            update acc;
        }catch(Exception e){

        }


        Test.stopTest();
    }

    @isTest
    static void faseWeaCheckCLE_Embargo(){
        Test.startTest();

        system.runAs(new User(id=Userinfo.getUserId())){
            delete [select id from GestioneParcoClienti__c];
        }
    
        Z_CAP__c cap = getCaps()[0];

        //Creazione cliente
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        acc.RecordTypeId 				= recTypeAnagWEAId;
        acc.KYC_FatturatoPotenziale__c 	= 0.1;
        insert acc;
        
        acc.Z_AreaAmm__c				='M1';
        acc.CodiceSDI__c				='0000000';
        acc.FaseWEA__c					=AccountHandler.faseWeaCheckCLE;

        try{
            update acc;
        }catch(Exception e){

        }
        
        Test.stopTest();
    }
    
    @isTest
    static void faseWeaCheckCLE_EmbargoParziale(){
        Test.startTest();

        system.runAs(new User(id=Userinfo.getUserId())){
            delete [select id from GestioneParcoClienti__c];
        }
    
        Z_CAP__c cap = getCaps()[0];

        //Creazione cliente
        Account acc                     = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        acc.RecordTypeId 				= recTypeAnagWEAId;
        acc.KYC_FatturatoPotenziale__c 	= 0.1;
        acc.Z_KYC_Embargo__c			= AccountHandler.embargoParziale;
        insert acc;
        
        acc.Z_AreaAmm__c				='M1';
        acc.CodiceSDI__c				='0000000';
        acc.FaseWEA__c					=AccountHandler.faseWeaCheckCLE;
        
        try{
            update acc;
        }catch(Exception e){

        }
        
        Test.stopTest();
    }
    
    @isTest
    static void faseWeaCheckCLE_EmbargoParzialeKYBP(){
        Test.startTest();
        
        system.runAs(new User(id=Userinfo.getUserId())){
            delete [select id from GestioneParcoClienti__c];
        }
        
        Z_CAP__c cap = getCaps()[0];
        
        //Creazione cliente
        Account acc                     = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        acc.RecordTypeId 				= recTypeAnagWEAId;
        acc.KYC_FatturatoPotenziale__c 	= 0.1;
        acc.Z_KYC_Embargo__c			= AccountHandler.embargoParziale;
        insert acc;
        
        acc.Z_AreaAmm__c				='M1';
        acc.CodiceSDI__c				='0000000';
        acc.FaseWEA__c					=AccountHandler.faseWeaCheckCLE;
        acc.KYBP_isPending__c           = true;
        
        try{
            update acc;
            system.assert(false,'Expecting exception due KYBP Pending');
        }catch(Exception e){
            system.assert(true);
        }
    
        acc.KYBP_isPending__c           = false;
        acc.KYBP_Necessario__c          = true;
        acc.KYBP_Esito__c               = Cost.KYBP_Esito_FAIL;
        try{
            update acc;
            system.assert(false,'Expecting exception due failed KYBP');
        }catch(Exception e){
            system.assert(true);
        }
        
        Test.stopTest();
    }
    
    @isTest
    static void faseWeaCheckCLE_EmbargoParzialeKYBP_2(){
        Test.startTest();
        
        system.runAs(new User(id=Userinfo.getUserId())){
            delete [select id from GestioneParcoClienti__c];
        }
        
        Z_CAP__c cap = getCaps()[0];
        
        //Creazione cliente
        Account acc                     = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        acc.RecordTypeId 				= recTypeAnagWEAId;
        acc.KYC_FatturatoPotenziale__c 	= 0.1;
        acc.Z_KYC_Embargo__c			= AccountHandler.embargoParziale;
        //Cliente non fatturabile
        acc.Z_Stato_Fatt__c             = true;
        //
        insert acc;
        
        try{
            update new Account( Id                  = acc.Id,
                                KYBP_isPending__c   = false,
                                KYBP_Necessario__c  = true,
                                KYBP_Esito__c       = Cost.KYBP_Esito_FAIL,
                                Z_AreaAmm__c        = 'M1',
                                CodiceSDI__c        = '0000000',
                                FaseWEA__c          = AccountHandler.faseWeaCheckCLE
            );
            system.assert(false,'Expecting exception due failed KYBP');
        }catch(Exception e){
            system.assert(true);
        }
        
        Test.stopTest();
    }
    
    @isTest
    static void faseWeaCheckCLE_AccDeactiveKYBP(){
        
        Test.startTest();
        
        Z_CAP__c cap = getCaps()[0];
        
        //Creazione cliente
        Account acc                     = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        acc.RecordTypeId 				= recTypeAnagWEAId;
        acc.KYC_FatturatoPotenziale__c 	= 0.1;
        acc.Z_KYC_Embargo__c			= AccountHandler.embargoParziale;
        //Cliente non fatturabile
        acc.Z_Stato_Fatt__c             = true;
        //
        insert acc;
        
        //Creazione contatto
        Contact con     = TestMethod_Data.createContact();
        con.AccountId   = acc.Id;
        insert con;
        //
    
        system.runAs(new User(id=Userinfo.getUserId())){
            UserPermission__c upCS = TestMethod_Data.createUserPermissionCS();
            upCS.Z_BypassDisattivaTrigger__c = true;
            insert upCS;
            
            TriggerUtilities.isBypassTrigger = null;
        }
        
        try{
            update new Account( Id                  = acc.Id,
                                KYBP_isPending__c   = false,
                                KYBP_Necessario__c  = true,
                                KYBP_Esito__c       = Cost.KYBP_Esito_FAIL,
                                Z_AreaAmm__c        = 'M1',
                                CodiceSDI__c        = '0000000'
            );
        }catch(Exception e){
        
        }
        
        Test.stopTest();
    }
    
    @isTest
    static void faseWeaCheckCLE_CorruptCheck_1(){
        Test.startTest();

        system.runAs(new User(id=Userinfo.getUserId())){
            delete [select id from GestioneParcoClienti__c];
        }
    
        Z_CAP__c cap = getCaps()[0];

        //Creazione cliente
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        acc.RecordTypeId 				= recTypeAnagWEAId;
        acc.KYC_FatturatoPotenziale__c 	= 10000000;
        acc.Z_KYC_Embargo__c			= AccountHandler.embargoParziale;
        acc.KYC_CorruptionCheck__c		= AccountHandler.corruptToCheck;
        insert acc;


        acc.isMailUfficioLegaleSent__c	= false;
        acc.FaseWEA__c					=AccountHandler.faseWeaCheckCLE;

        try{
            update acc;
        }catch(Exception e){

        }


        Test.stopTest();
    }

    @isTest
    static void faseWeaCheckCLE_CorruptCheck_2(){
        Test.startTest();

        system.runAs(new User(id=Userinfo.getUserId())){
            delete [select id from GestioneParcoClienti__c];
        }
    
        Z_CAP__c cap = getCaps()[0];

        //Creazione cliente
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        acc.RecordTypeId 					= recTypeAnagWEAId;
        acc.KYC_FatturatoPotenziale__c 		= 10000000;
        acc.Z_KYC_Embargo__c				= AccountHandler.embargoParziale;
        acc.KYC_CorruptionCheck__c			= AccountHandler.corruptToCheck;
        acc.FeedbackUfficioLegale__c		= AccountHandler.feedbackLegalKO;
        insert acc;

        Z_WEA_Documenti__c doc1 = new Z_WEA_Documenti__c(Account__c=acc.id);
        insert doc1;

        Z_WEA_Documenti__c doc2 = new Z_WEA_Documenti__c(Account__c=acc.id);
        insert doc2;

        update acc;

        acc.isMailUfficioLegaleSent__c	= false;
        acc.FaseWEA__c					=AccountHandler.faseWeaCheckCLE;
        acc.Z_AreaAmm__c				='M1';

        try{
            update acc;
        }catch(Exception e){

        }


        Test.stopTest();
    }

    @isTest
    static void faseWeaRifiutoCLE(){
        Test.startTest();
        system.runAs(new User(id=Userinfo.getUserId())){
            delete [select id from GestioneParcoClienti__c];
        }
    
        Z_CAP__c cap = getCaps()[0];

        //Creazione cliente
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        acc.RecordTypeId 				= recTypeAnagWEAId;
        acc.KYC_FatturatoPotenziale__c 	= 10000000;
        acc.Z_KYC_Embargo__c			= AccountHandler.embargoParziale;
        acc.KYC_CorruptionCheck__c		= AccountHandler.corruptToCheck;
        insert acc;


        acc.isMailUfficioLegaleSent__c	= false;
        acc.FaseWEA__c					=AccountHandler.faseWeaRifiutoCLE;

        try{
            update acc;
        }catch(Exception e){

        }


        Test.stopTest();
    }

    @isTest
    static void test_checkAccountKYC(){
        Test.startTest();

        system.runAs(new User(id=Userinfo.getUserId())){
            delete [select id from GestioneParcoClienti__c];
        }
    
        Z_CAP__c cap = getCaps()[0];

        //Creazione cliente
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        acc.RecordTypeId 				= recTypeAnagWEAId;
        acc.KYC_FatturatoPotenziale__c 	= 10000000;
        acc.Z_KYC_Embargo__c			= AccountHandler.embargoParziale;
        acc.KYC_CorruptionCheck__c		= AccountHandler.corruptToCheck;
        insert acc;

        WFCAFGUtilities.stop 					= false;
        variabilistatiche.runUpdateAccStartWEA 	= false;

        acc.Z_KYC_Check__c = true;

        update acc;

        Test.stopTest();
    }
    
    @testSetup
    static void generateData(){

        riassegnazioneAccountFTC2RVM__c mc = new riassegnazioneAccountFTC2RVM__c();
        MC.Users__c = 'floriano.monteduro@bticino.com;floriano.monteduro@bticino.com.quality';
        mc.accountMacroCat__c = 'EC;CFI;GD';
        MC.User2__c = 'federico.marelli@bticino.com;federico.marelli@bticino.com.quality';
        mc.accountMacroCat2__c = 'IT';
        MC.UserInd__c = 'federico.marelli@bticino.com;federico.marelli@bticino.com.quality';
        insert mc;
        //Rchinnici:14/02/2022, cambio ruolo
        TestMethod_Data.setCurrUserToProfile('STC-BO');
        //

        //Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;

        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;

        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;

        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;

		Server__c servCS = TestMethod_Data.createServerCS();
   		insert servCS;

		//Creazione custom setting per escludere campagna privacy contatto
		TestMethod_Data.createCampaignCustomSetting();
		GestioneParcoClienti__c gpc = new GestioneParcoClienti__c();
        gpc.flag_disattiva_trigger_e_reg_conv__c = false;

        insert gpc;
		Emailtemplate emTempl;

		system.runAs(new User(Id=userInfo.getUserId())){
			//creazione email template
			emTempl = TestMethod_Data.createEmailTemplate('MyFakeDevName');
			insert emTempl;
		}

		//Inserimento custom setting email
		Email__c emCS = TestMethod_Data.createEmailCustomSetting();
		emCS.MailErrInvioPrivacy__c = emTempl.developerName;
		update emCS;

        //Generazione custom setting per trigger intervento_AU_Approvazione
        Utility__c utCS = TestMethod_Data.createUtilityCustomSetting();
        /*utCS.AreeCompetenzaOwnerTrattativa__c = 'fake';*/
        update utCS;
    }
}