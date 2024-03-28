@isTest
public class Test_WithoutSharing {

	static testMethod void insertArticoliMO() {
       
		try{
       	
       		WithoutSharing_Utilities.insertArticoliMO(null);
       		system.assert(false,'Attesa eccezione per parametro null');
       		
		}catch(Exception e){
		
			system.assert(true,'');
		}
        
    }
    
    static testMethod void insertPreventivoCaricato() {
       
		try{
       	
       		WithoutSharing_Utilities.insertPreventivoCaricato(null);
       		system.assert(false,'Attesa eccezione per parametro null');
       		
		}catch(Exception e){
		
			system.assert(true,'');
		}
        
    }

	/*Dario Buitta 2023-09-05 Pulizia
    static testMethod void AggiornaSquadraTrattativa() {
       
		try{
       	
       		WithoutSharing_Utilities.AggiornaSquadraTrattativa(null);
       		system.assert(false,'Attesa eccezione per parametro null');
       		
		}catch(Exception e){
		
			system.assert(true,'');
		}
        
    }*/
    
    static testMethod void updateGruppiOfferta() {
       
		try{
       	
       		WithoutSharing_Utilities.updateGruppiOfferta(null);
       		system.assert(false,'Attesa eccezione per parametro null');
       		
		}catch(Exception e){
		
			system.assert(true,'');
		}
        
    }
    
    static testMethod void updateOfferta() {
       
		try{
       	
       		WithoutSharing_Utilities.updateOfferta(null);
       		system.assert(false,'Attesa eccezione per parametro null');
       		
		}catch(Exception e){
		
			system.assert(true,'');
		}
        
    }
    
    static testMethod void upsertTask() {
       
		try{
       	
       		WithoutSharing_Utilities.upsertTask(null);
       		system.assert(false,'Attesa eccezione per parametro null');
       		
		}catch(Exception e){
		
			system.assert(true,'');
		}
        
    }
    
    static testMethod void updateGruppi() {
       
		try{
       	
       		WithoutSharing_Utilities.updateGruppi(null);
       		system.assert(false,'Attesa eccezione per parametro null');
       		
		}catch(Exception e){
		
			system.assert(true,'');
		}
        
    }

	/*Dario Buitta 2023-09-01 Pulizia
    static testMethod void updateRichPrev() {
       
		try{
       	
       		WithoutSharing_Utilities.updateRichPrev(null);
       		system.assert(false,'Attesa eccezione per parametro null');
       		
		}catch(Exception e){
		
			system.assert(true,'');
		}
        
    }*/
    
    static testMethod void updateContentVersion() {
       
		try{
       	
       		WithoutSharing_Utilities.updateContentVersion(null);
       		system.assert(false,'Attesa eccezione per parametro null');
       		
		}catch(Exception e){
		
			system.assert(true,'');
		}
        
    }
	/*Dario Buitta 2023-08-03 Pulizia
	static testMethod void queryBudgetSpesaRegion() {

		List<SObject>	listSobj	=	WithoutSharing_Utilities.queryBudgetSpesaRegion(new List<User>(), null);
		system.assert(listSobj.isEmpty(),'lista vuota per parametri null');

	}*/
    
    static testMethod void getContoDepositoCAT() {
       
		List<SObject>	listSobj	=	WithoutSharing_Utilities.getContoDepositoCAT(new Z_Intervento__c(), null);
		system.assert(listSobj.isEmpty(),'lista vuota per parametri null');
       		
    }
}