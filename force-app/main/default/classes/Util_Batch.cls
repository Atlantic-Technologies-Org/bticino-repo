/**
*	Autore:			Andrea Borsani 
*	Data creazione:	16/04/2018
*	Descrizione:	Contiene metodi di utilità generale sui batch apex
*
*	Copertura:		classe Batch_SquadreRichPrev
**/
public class Util_Batch {
    
    
    public static AsyncApexJob checkJobResult(Id jobId){
    	
    	//Verifico eventuali errori all'interno del batch
        AsyncApexJob aaj = [SELECT Id, NumberOfErrors, CreatedBy.Email
                            FROM AsyncApexJob 
                            WHERE Id =:jobId and
                            		jobType!='BatchApexWorker'];
    	
    	return aaj;
    }
}