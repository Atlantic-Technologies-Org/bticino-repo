/**
*	Autore:			Andrea Borsani
*	Data creazione: 01/10/2013
*	Descrizione:	Classe che schedula il batch per l'invio delle mail
*					che non sono state inoltrate, a causa del raggiungimento
*					del limite giornaliero
*
**/
global class Sched_CodaEmail implements Schedulable { 
    
    //per schedularlo ogni ora
	/*
	String sched = '0 0 * * *  ?';
	system.schedule('Sched_CodaEmail', sched, new Sched_CodaEmail());
	*/
    global void execute(SchedulableContext sc) 
    {
        Type targettype = Type.forName('Batch_CodaEmail');   
        if(targettype!=null) {
            IScheduleDispatched obj = (IScheduleDispatched)targettype.NewInstance();
            obj.runBatch(sc);
        } 
    }
    
    //Interfaccia per la schedulazione dei processi apex
    public Interface IScheduleDispatched{
		 
        void runBatch(SchedulableContext sc); 
    }
    
	/*
	//Vecchia modalità che impedisce la modifica della classe
	//"Batch_CodaEmail", una volta schedulata
   	global void execute(SchedulableContext sc) { 
    	database.executebatch(new Batch_CodaEmail());
   	}
	*/
	
}