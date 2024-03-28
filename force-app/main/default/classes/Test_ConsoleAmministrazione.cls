@isTest
public class Test_ConsoleAmministrazione {

    static testMethod void consoleAmministrazione() {
    	
       Profile idProf =[select id from Profile where name='Z_FTC_MKT'];	
       
       Z_Abilitazioni_MDN__c abil = new Z_Abilitazioni_MDN__c();
       abil.Z_Attiva__c = true;
       abil.Z_MDN__c = '01';
       abil.Z_ModalitaRecupero__c = 'MR01';
       //19/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
       //abil.Z_Region__c = '01';
       //
       abil.Z_PermettiAnnoSuccessivo__c = false;
       insert abil;
       
       Z_Abilitazioni_MDN__c abil2 = new Z_Abilitazioni_MDN__c();
       abil2.Z_Attiva__c = true;
       abil2.Z_MDN__c = '01';
       abil2.Z_ModalitaRecupero__c = 'MR02';
       //19/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
       //abil2.Z_Region__c = '01';
       //
       abil2.Z_PermettiAnnoSuccessivo__c = false;
       abil2.Z_BloccoCreazioneDa__c = date.today()-1;
       abil2.Z_BloccoCreazioneA__c  = date.today();
       insert abil2;
       
       Z_Abilitazione_Profili_MDN__c ap = new Z_Abilitazione_Profili_MDN__c();
       ap.Abilitazioni_MDN__c = abil.id;
       ap.Z_MDN__c = abil.Z_MDN__c;
       ap.Z_Nome_profilo__c = 'Z_FTC_MKT';
       ap.Z_Operazione__c = 'Creazione';
       //19/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
       ap.Z_ExternalID__c = //abil.Z_Region__c+
       						'-'+abil.Z_MDN__c+'-'+'MR01'+'-'+'Z_FTC_MKT'+'-Creazione'; 
       ap.Z_Id_profilo__c = idProf.id;
       insert ap;
       
       PageReference pageRef = Page.consoleAmministrazione;
       Test.setCurrentPage(pageRef);
        
        consoleAmministrazione that = new consoleAmministrazione();
        
        that.isActive =true;
        //19/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
        //that.abMDN.Z_Region__c ='01';
        that.abMDN.Z_MDN__c = '01';
        that.cerca();
        that.isActive = false;
        that.cerca();
        that.goToActiveInactive();
        that.goToEdit();
        that.gotoEsci();
        that.goToModificaBlocchi();
        that.goToModificaProfili();
        
    }
    
	static testMethod void consoleAttivaDisattiva() {
		
       Profile idProf =[select id from Profile where name='Z_FTC_MKT'];
       	
       Z_Abilitazioni_MDN__c abil = new Z_Abilitazioni_MDN__c();
       abil.Z_Attiva__c = true;
       abil.Z_MDN__c = '01';
       abil.Z_ModalitaRecupero__c = 'MR01';
       //19/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
       //abil.Z_Region__c = '01';
       //
       abil.Z_PermettiAnnoSuccessivo__c = false;
       insert abil;
       
       Z_Abilitazioni_MDN__c abil2 = new Z_Abilitazioni_MDN__c();
       abil2.Z_Attiva__c = true;
       abil2.Z_MDN__c = '01';
       abil2.Z_ModalitaRecupero__c = 'MR02';
       //19/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
       //abil2.Z_Region__c = '01';
       //
       abil2.Z_PermettiAnnoSuccessivo__c = false;
       abil2.Z_BloccoCreazioneDa__c = date.today()-1;
       abil2.Z_BloccoCreazioneA__c  = date.today();
       insert abil2;
       
       Z_Abilitazione_Profili_MDN__c ap = new Z_Abilitazione_Profili_MDN__c();
       ap.Abilitazioni_MDN__c = abil.id;
       ap.Z_MDN__c = abil.Z_MDN__c;
       ap.Z_Nome_profilo__c = 'Z_FTC_MKT';
       ap.Z_Operazione__c = 'Creazione';
       //19/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
       ap.Z_ExternalID__c = //abil.Z_Region__c+
       						'-'+abil.Z_MDN__c+'-'+'MR01'+'-'+'Z_FTC_MKT'+'-Creazione';
       //
       ap.Z_Id_profilo__c = idProf.id;
       insert ap;
       
        PageReference pagex = Page.consoleAttivaDisattivaProfili;
        Test.setCurrentPage(pagex);
        ConsoleAttivaDisattivaProfili attiv = new ConsoleAttivaDisattivaProfili();
        
        //19/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
        //attiv.filtro.Z_Region__c ='01';
        //
        attiv.filtro.Z_MDN__c = '01';
        attiv.filtroAtt='Tutti';
        attiv.cerca();
        attiv.filtro.Z_MDN__c = null;
        attiv.cerca();
        attiv.goTo();
        attiv.tutti();
        attiv.nessuno();
        attiv.goToEsci();
        attiv.goToActive();
        attiv.goToInactive();
    }
    
    
    static testMethod void consoleblocchi() {
    	
       Profile idProf =[select id from Profile where name='Z_FTC_MKT'];	
       
       Z_Abilitazioni_MDN__c abil = new Z_Abilitazioni_MDN__c();
       abil.Z_Attiva__c = true;
       abil.Z_MDN__c = '01';
       abil.Z_ModalitaRecupero__c = 'MR01';
       //19/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
       //abil.Z_Region__c = '01';
       //
       abil.Z_PermettiAnnoSuccessivo__c = false;
       insert abil;
       
       Z_Abilitazioni_MDN__c abil2 = new Z_Abilitazioni_MDN__c();
       abil2.Z_Attiva__c = true;
       abil2.Z_MDN__c = '01';
       abil2.Z_ModalitaRecupero__c = 'MR02';
       //19/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
       //abil2.Z_Region__c = '01';
       //
       abil2.Z_PermettiAnnoSuccessivo__c = false;
       abil2.Z_BloccoCreazioneDa__c = date.today()-1;
       abil2.Z_BloccoCreazioneA__c  = date.today();
       insert abil2;
       
       Z_Abilitazione_Profili_MDN__c ap = new Z_Abilitazione_Profili_MDN__c();
       ap.Abilitazioni_MDN__c = abil.id;
       ap.Z_MDN__c = abil.Z_MDN__c;
       ap.Z_Nome_profilo__c = 'Z_FTC_MKT';
       ap.Z_Operazione__c = 'Creazione';
       
       //19/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
       ap.Z_ExternalID__c = //abil.Z_Region__c+
       						'-'+abil.Z_MDN__c+'-'+'MR01'+'-'+'Z_FTC_MKT'+'-Creazione';
       //
       
       ap.Z_Id_profilo__c = idProf.id;
       insert ap;
       
        PageReference pagex = Page.consoleModificaBlocchi;
        Test.setCurrentPage(pagex);
        consoleModificaBlocchi attiv = new consoleModificaBlocchi();
        consoleModificaBlocchi.customBlocchi cb = new consoleModificaBlocchi.customBlocchi();
		cb.AbMDN = new Z_Abilitazioni_MDN__c();
		cb.AbMDN.Z_MDN__c = abil.Z_MDN__c;
		cb.MDRAttive.add(new SelectOption('Z_FTC_MKT','Z_FTC_MKT'));
		cb.MDRAttive.sort();
		
		attiv.cblocchi.add(cb);
        //19/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
        //attiv.abil.Z_Region__c ='01';
        //
        attiv.abil.Z_MDN__c = '01';
        
        attiv.toCreaAll();
        attiv.toErogaAll();
        attiv.FromCreaAll();
        attiv.FromErogaAll();
        attiv.NextYearAll();
        attiv.saveAll();
    }
    
	static testMethod void consoleprofili() {
		
       Profile idProf =[select id, Name from Profile where name='Z_FTC_MKT'];
       
       Z_Abilitazioni_MDN__c abil = new Z_Abilitazioni_MDN__c();
       abil.Z_Attiva__c = true;
       abil.Z_MDN__c = '01';
       abil.Z_ModalitaRecupero__c = 'MR01';
       
       //19/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
       //abil.Z_Region__c = '01';
       //
       abil.Z_PermettiAnnoSuccessivo__c = false;
       insert abil;
       
       Z_Abilitazioni_MDN__c abil2 = new Z_Abilitazioni_MDN__c();
       abil2.Z_Attiva__c = true;
       abil2.Z_MDN__c = '01';
       abil2.Z_ModalitaRecupero__c = 'MR02';
       
       //19/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
       //abil2.Z_Region__c = '01';
       //
       abil2.Z_PermettiAnnoSuccessivo__c = false;
       abil2.Z_BloccoCreazioneDa__c = date.today()-1;
       abil2.Z_BloccoCreazioneA__c  = date.today();
       insert abil2;
       
       Z_Abilitazione_Profili_MDN__c ap = new Z_Abilitazione_Profili_MDN__c();
       ap.Abilitazioni_MDN__c = abil.id;
       ap.Z_MDN__c = abil.Z_MDN__c;
       ap.Z_Nome_profilo__c = 'Z_FTC_MKT';
       ap.Z_Operazione__c = 'Creazione';
       
       //19/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
       ap.Z_ExternalID__c = //abil.Z_Region__c+
       						'-'+abil.Z_MDN__c+'-'+'MR01'+'-'+'Z_FTC_MKT'+'-Creazione'; 
       ap.Z_Id_profilo__c = idProf.id;
       insert ap;
       
        PageReference pagex = Page.consoleModificaProfili;
        Test.setCurrentPage(pagex);
        consoleModificaProfili attiv = new consoleModificaProfili();
        /*consoleModificaProfili.customProfile cb = new consoleModificaProfili.cucustomProfile();
		cb.AbMDN = new Z_Abilitazioni_MDN__c();
		cb.AbMDN.Z_MDN__c = abil.Z_MDN__c;
		cb.MDRAttive.add(new SelectOption('Z_FTC_MKT','Z_FTC_MKT'));
		cb.MDRAttive.sort();
		attiv.cblocchi.add(cb);*/
		
		attiv.lModRecSel.add(new SelectOption('MR01','MR01'));
		//attiv.listProfCrea.add('Z_FTC_MKT');
		attiv.listProfSelCrea.add(new SelectOption(idProf.Id,'Z_FTC_MKT' ));
		attiv.listProfSelEroga.add(new SelectOption(idProf.Id,'Z_FTC_MKT' ));
		attiv.filtroSelezionato = 'Z_FTC_MKT';
        //19/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
        //attiv.abil.Z_Region__c ='01';
        //
        attiv.abil.Z_MDN__c = '01';
        attiv.Allpr.put(idProf.Id, 'Z_FTC_MKT');
        attiv.salvaProfili();
        attiv.Annulla();
        attiv.filtraMDR();
        
    }
    
    static testMethod void consoleAmmMod() {
    	
       Profile idProf =[select id, Name from Profile where name='Z_FTC_MKT'];	
       
       Z_Abilitazioni_MDN__c abil = new Z_Abilitazioni_MDN__c();
       abil.Z_Attiva__c = true;
       abil.Z_MDN__c = '01';
       abil.Z_ModalitaRecupero__c = 'MR01';
       //19/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
       //abil.Z_Region__c = '01';
       //
       abil.Z_PermettiAnnoSuccessivo__c = false;
       insert abil;
       
       Z_Abilitazioni_MDN__c abil2 = new Z_Abilitazioni_MDN__c();
       abil2.Z_Attiva__c = true;
       abil2.Z_MDN__c = '01';
       abil2.Z_ModalitaRecupero__c = 'MR02';
       //19/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
       //abil2.Z_Region__c = '01';
       //
       abil2.Z_PermettiAnnoSuccessivo__c = false;
       abil2.Z_BloccoCreazioneDa__c = date.today()-1;
       abil2.Z_BloccoCreazioneA__c  = date.today();
       insert abil2;
       
       Z_Abilitazione_Profili_MDN__c ap = new Z_Abilitazione_Profili_MDN__c();
       ap.Abilitazioni_MDN__c = abil.id;
       ap.Z_MDN__c = abil.Z_MDN__c;
       ap.Z_Nome_profilo__c = 'Z_FTC_MKT';
       ap.Z_Operazione__c = 'Creazione';
       //19/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
       ap.Z_ExternalID__c = //abil.Z_Region__c+
       						'-'+abil.Z_MDN__c+'-'+'MR01'+'-'+'Z_FTC_MKT'+'-Creazione'; 
       ap.Z_Id_profilo__c = idProf.id;
       insert ap;
        
        PageReference pagex = Page.consoleAmmModifica;
        pagex.getParameters().put('IdConf', abil.Id);
        Test.setCurrentPage(pagex);
        consoleAmmModifica attiv = new consoleAmmModifica();
        
        /*consoleModificaProfili.customProfile cb = new consoleModificaProfili.cucustomProfile();
		cb.AbMDN = new Z_Abilitazioni_MDN__c();
		cb.AbMDN.Z_MDN__c = abil.Z_MDN__c;
		cb.MDRAttive.add(new SelectOption('Z_FTC_MKT','Z_FTC_MKT'));
		cb.MDRAttive.sort();
		attiv.cblocchi.add(cb);*/
		ConsoleAmmModifica.Tab t= new ConsoleAmmModifica.Tab();
		t.AbMDN = new Z_Abilitazioni_MDN__c();
		t.AbMDN.Z_MDN__c = abil.Z_MDN__c;
		t.lProfCrea.add(new SelectOption('Z_FTC_MKT','Z_FTC_MKT'));
		t.lProfErog.add(new SelectOption('Z_FTC_MKT','Z_FTC_MKT'));
		t.etichetta = 'Z_FTC_MKT';
		attiv.listaTab.add(t);
		//attiv.listProfCrea.add('Z_FTC_MKT');
		//attiv.listProfSelCrea.add(idProf.Id);
		//attiv.listProfSelEroga.add(idProf.Id);
		attiv.filtroSelezionato = 'Z_FTC_MKT';
        //19/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
        //attiv.abil.Z_Region__c ='01';
        //
        attiv.abil.Z_MDN__c = '01';
        
        attiv.save();
        attiv.Annulla();        
    }
    
    /*
    @isTest(SeeAllData=true)
    static void Test_CreaOpportunity(){
    	
       	VariabiliStatiche.runTestForOpptyCheckModRec = true;
       	VariabiliStatiche.stopVerificaAssociazioneAutoProf =true;
       
       	UserRole uRole = [Select Id, name from UserRole where name like 'FTC-MKT-'];
       	Profile idProf =[select id from Profile where name='Z_FTC_MKT' ];
       	
       	User utente = TestMethod_Data.createUser();
       	utente.UserRoleId = uRole.Id;
       	utente.ProfileId = idProf.Id;
       	
		system.runAs(utente){
			
		    PageReference pageRefCreaTratt = Page.CreaOpportuntityNew;
		    Test.setCurrentPage(pageRefCreaTratt);
		    
		    ApexPages.StandardController stdController = new ApexPages.StandardController(new Opportunity());
		    CreaOpportunityNew co = new CreaOpportunityNew(stdController);
		    co.modRecuperoSel();
		    
		    co.save();
		    
		    stdController = new ApexPages.StandardController(new Opportunity());
		    co = new CreaOpportunityNew (stdController);
		    
		    //Richiamo alcuni metodi
		    co.Back();
        }
     
        PageReference pageRefCreaTratt2 = Page.CreaOpportuntityNew;
        Test.setCurrentPage(pageRefCreaTratt2);
        
        ApexPages.StandardController stdController2 = new ApexPages.StandardController(new Opportunity());
        CreaOpportunityNew co2 = new CreaOpportunityNew(stdController2);
        co2.modRecuperoSel();
        co2.save();
    }
    */
}