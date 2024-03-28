/**
*	Autore:			Andrea Borsani
*	Data creazione: 28/11/2017
*	Descrizione:	Classe utilizzata per avviare il batch di invio dell'informativa
*					della privacy, mediante trigger
**/
global class Sched_BatchInvioPrivacy implements Schedulable {
    
    global Batch_InvioPrivacy batchInvioPrivacy;

	public Sched_BatchInvioPrivacy(){}
	
	public Sched_BatchInvioPrivacy(Batch_InvioPrivacy batchInvioPrivacy){
		
		this.batchInvioPrivacy = batchInvioPrivacy;
	}

    global void execute(SchedulableContext sc){
    	
        if(batchInvioPrivacy!=null){	//Esecuzione da trigger
        
        	//Rimuove la schedulazione dai "processi pianificati"
        	system.abortJob(sc.getTriggerID());	
        	invioPrivacy();
        	
        }else{
        	
        	//Esecuzione da schedulazione pianificata, qualora fosse necessaria
        	Type targettype = Type.forName('Batch_InvioPrivacy');   
	        if(targettype!=null) {
	            IScheduleDispatched obj = (IScheduleDispatched)targettype.NewInstance();
	            obj.runBatch(sc);
	        }
        } 	
    }
    
    void invioPrivacy(){
   		
   		Database.executeBatch(batchInvioPrivacy);
   	}
    
    //Interfaccia per la schedulazione dei processi apex
    public Interface IScheduleDispatched{
		 
        void runBatch(SchedulableContext sc); 
    }
    
}