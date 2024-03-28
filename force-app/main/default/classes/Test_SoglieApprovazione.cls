@isTest
public class Test_SoglieApprovazione {
        
    //31/08/2010:ABorsani: spostato metodo di test dalla classe SoglieAppr_Manager
    //27/10/2010:ABorsani: aggiornato metodo di test
    public static testmethod void SoglieApprManager_Insert(){
    	        
        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Z_Soglia_Approvazione__c());
        
        //Forzo id ruolo = null e faccio girare i salvataggi
        SoglieAppr_Manager that = new SoglieAppr_Manager(stdCtrl);
        system.assert(that.listSORich[0].getValue()==SoglieAppr_Manager.noSel,'Attesa alcuna selezione del ruolo richiedente');
        system.assert(!that.listSORich.isEmpty(),'Attesa presenza ruoli');
        
        that.selectedIdRoleAppr = that.listSOAppr[0].getValue();
        that.save();
        system.assert(that.newSoglia.Id!=null,'Atteso inserimento soglia');
        
        Z_Soglia_Approvazione__c saCheck = checkSoglia(that.newSoglia.Id);
        system.assert(saCheck.Z_Id_Ruolo__c == that.selectedIdRoleAppr,'Attesa corrsipondenza con ruolo approvatore');
        system.assert(saCheck.Z_Id_Ruolo_Rich__c== that.newSoglia.Z_Id_Ruolo_Rich__c && String.isBlank(saCheck.Z_Id_Ruolo_Rich__c),
        				'Atteso ruolo richiedente uguale a null invece di ['+saCheck.Z_Id_Ruolo_Rich__c+']');
        
        PageReference retPage = that.saveAndNew();
        system.assert(retPage.getUrl()==SoglieAppr_Manager.newRetPageUrl,
        				'Atteso reindirizzamento su ['+SoglieAppr_Manager.newRetPageUrl+'] invece di ['+retPage.getUrl()+']');
        
        //compilo l'id ruolo e faccio girare il salva
        that = new SoglieAppr_Manager(stdCtrl);
        that.selectedIdRoleAppr	= that.listSOAppr[1].getValue();
        that.save();
        
        saCheck = checkSoglia(that.newSoglia.Id);
        system.assert(saCheck.Z_Id_Ruolo__c == that.selectedIdRoleAppr && !String.isBlank(saCheck.Z_Id_Ruolo__c),
        				'Atteso ruolo richiedente uguale a ['+that.selectedIdRoleAppr+'] invece di ['+saCheck.Z_Id_Ruolo__c+']');
        
        //Copertura metodi
        that.getMDN();
        that.cancel();
    }
    
    static testMethod void SoglieAppManager_Update(){
    	        
        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Z_Soglia_Approvazione__c());
        
        //Forzo id ruolo = null e faccio girare i salvataggi
        SoglieAppr_Manager that = new SoglieAppr_Manager(stdCtrl);
        system.assert(that.listSORich[0].getValue()==SoglieAppr_Manager.noSel,'Attesa alcuna selezione del ruolo richiedente');
        system.assert(!that.listSORich.isEmpty(),'Attesa presenza ruoli');
        
        that.selectedIdRoleAppr = that.listSOAppr[0].getValue();
        that.save();
        system.assert(that.newSoglia.Id!=null,'Atteso inserimento soglia');
        
        Z_Soglia_Approvazione__c saCheck = checkSoglia(that.newSoglia.Id);
        stdCtrl = new ApexPages.StandardController(saCheck);
        
        that = new SoglieAppr_Manager(stdCtrl);
        system.assert(that.selectedIdRoleAppr == saCheck.Z_Id_Ruolo__c,'Attesa corrispondenza ruolo approvatore');
        system.assert(that.selectedIdRoleRich == saCheck.Z_Id_Ruolo_Rich__c,'Attesa corrispondenza ruolo richiedente');
    }
    
    static testMethod void SoglieAppManager_ruoloRich(){
    	
    	Test.startTest();
    	
    	ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Z_Soglia_Approvazione__c());
        
        SoglieAppr_Manager that = new SoglieAppr_Manager(stdCtrl);
        system.assert(that.listSORich[0].getValue()==SoglieAppr_Manager.noSel,'Attesa alcuna selezione del ruolo richiedente');
        system.assert(!that.listSORich.isEmpty(),'Attesa presenza ruoli');
        
        that.selectedIdRoleAppr = that.listSOAppr[1].getValue();
        that.selectedIdRoleRich = that.listSORich[1].getValue();
        that.save();
        
        Z_Soglia_Approvazione__c saCheck = checkSoglia(that.newSoglia.Id);
        system.assert(saCheck.Z_Id_Ruolo__c == that.selectedIdRoleAppr,'Attesa corrsipondenza con ruolo approvatore');
        system.assert(saCheck.Z_Id_Ruolo_Rich__c== that.newSoglia.Z_Id_Ruolo_Rich__c && !String.isBlank(saCheck.Z_Id_Ruolo_Rich__c),
        				'Atteso ruolo richiedente uguale a ['+that.newSoglia.Z_Id_Ruolo_Rich__c+'] invece di ['+saCheck.Z_Id_Ruolo_Rich__c+']');
        				
        //Tentativo di assegnare utente con ruolo diverso da quello assegnato
        Id currUserRoleId = UserInfo.getUserRoleId();
        stdCtrl = new ApexPages.StandardController(saCheck);
    	that = new SoglieAppr_Manager(stdCtrl);
        
        if(currUserRoleId!=saCheck.Z_Id_Ruolo_Rich__c){
        	
        	that.newSoglia.Z_UtenteRich__c = UserInfo.getUserId();
        
        	PageReference retPage = that.save();
        	system.assert(retPage==null,'Atteso errore perché si tenta di impostare un richidente con un rulo diverso da quello scelto');
        	
        	boolean found = false;
       		for(ApexPages.Message msg: ApexPages.getMessages())
          		if(msg.getDetail().startsWith(SoglieAppr_Manager.invalidRich))
            		found = true;
        	system.assert(found,'Atteso messaggio di errore che per il richiedente');
        	
        }
        
        Test.stopTest();
    }
    
    static testMethod void SoglieAppManager_ruoloApprov(){
    	
    	Test.startTest();
    	
    	ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Z_Soglia_Approvazione__c());
        
        SoglieAppr_Manager that = new SoglieAppr_Manager(stdCtrl);
        system.assert(that.listSORich[0].getValue()==SoglieAppr_Manager.noSel,'Attesa alcuna selezione del ruolo richiedente');
        system.assert(!that.listSORich.isEmpty(),'Attesa presenza ruoli');
        
        that.selectedIdRoleAppr = that.listSOAppr[1].getValue();
        that.selectedIdRoleRich = that.listSORich[1].getValue();
        that.save();
        
        Z_Soglia_Approvazione__c saCheck = checkSoglia(that.newSoglia.Id);
        system.assert(saCheck.Z_Id_Ruolo__c == that.selectedIdRoleAppr,'Attesa corrsipondenza con ruolo approvatore');
        system.assert(saCheck.Z_Id_Ruolo_Rich__c== that.newSoglia.Z_Id_Ruolo_Rich__c && !String.isBlank(saCheck.Z_Id_Ruolo_Rich__c),
        				'Atteso ruolo richiedente uguale a ['+that.newSoglia.Z_Id_Ruolo_Rich__c+'] invece di ['+saCheck.Z_Id_Ruolo_Rich__c+']');
        				
        //Tentativo di assegnare utente con ruolo diverso da quello assegnato
        Id currUserRoleId = UserInfo.getUserRoleId();
        stdCtrl = new ApexPages.StandardController(saCheck);
    	that = new SoglieAppr_Manager(stdCtrl);
        
        if(currUserRoleId!=saCheck.Z_Id_Ruolo__c){
        	
        	PageReference retPage;
        	boolean found;
        	
        	//Simulazione ruolo nullo
        	that.newSoglia.Z_Id_Ruolo__c 	= null;
        	that.selectedIdRoleAppr			= null;
        	retPage = that.save();
        	system.assert(retPage==null,'Atteso errore perché il ruolo approvatore non è stato specificato');
        	
        	found = false;
       		for(ApexPages.Message msg: ApexPages.getMessages())
          		if(msg.getDetail().startsWith(SoglieAppr_Manager.missingRole))
            		found = true;
        	system.assert(found,'Atteso messaggio di errore che riguarda l\'assenza di ruolo approvatore');
        	
        	//
        	
        	//Ripristino ruolo approvatore
        	that.selectedIdRoleAppr			= that.listSOAppr[1].getValue();
        	that.newSoglia.Z_Utente_MKO__c 	= UserInfo.getUserId();
        
        	retPage = that.save();
        	system.assert(retPage==null,'Atteso errore perché si tenta di impostare un approvatore con un rulo diverso da quello scelto');
        	
        	found = false;
       		for(ApexPages.Message msg: ApexPages.getMessages())
          		if(msg.getDetail().startsWith(SoglieAppr_Manager.invalidApprov))
            		found = true;
        	system.assert(found,'Atteso messaggio di errore che riguarda per l\'approvatore');
        }
        
        Test.stopTest();
    }
    
    static testMethod void testDuplicato(){
    	
    	Test.startTest();
    	
    	ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Z_Soglia_Approvazione__c());
        
        SoglieAppr_Manager that = new SoglieAppr_Manager(stdCtrl);
        
        that.newSoglia.Z_MDN__c			= '01';
        that.selectedIdRoleAppr 		= that.listSOAppr[1].getValue();
        that.newSoglia.Z_UtenteRich__c 	= UserInfo.getUserId();
        that.save();
        
        //Creazione soglia duplicata
        that = new SoglieAppr_Manager(stdCtrl);
        
        that.newSoglia.Z_MDN__c			= '01';
        that.selectedIdRoleAppr 		= that.listSOAppr[1].getValue();
        that.newSoglia.Z_UtenteRich__c 	= UserInfo.getUserId();
        that.save();
        
        boolean found = false;
   		for(ApexPages.Message msg: ApexPages.getMessages())
      		if(msg.getSeverity()==ApexPages.Severity.Error)
        		found = true;
    	//system.assert(found,'Atteso messaggio di errore su per duplicato'); 
        
        Test.stopTest();
    }
    
    static Z_Soglia_Approvazione__c checkSoglia(id saId){
    	
    	return [Select Id, Z_MDN__c, Z_Valore_dal__c, Z_Valore_al__c, Z_Utente_MKO__c, Z_Id_Ruolo__c, 
            			Z_Nome_Ruolo__c, Z_Solo_Responsabili__c, Z_Id_Ruolo_Rich__c, Z_UtenteRich__c
    			from Z_Soglia_Approvazione__c
    			where id= :saId];
    }
    
    @testSetup
    static void generateData(){
    	
    	//Generazione di ruoli qualora non ce ne fossero a sistema
    	List<UserRole> listNewRoles = TestMethod_Data.createUserRole();
    	
    	insert listNewRoles;
    }
}