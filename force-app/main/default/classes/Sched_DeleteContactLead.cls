/**
*	Autore:			Riccardo Rotatori
*	Data creazione:	10/02/2016
*	Descrizione:	Classe che schedula il batch per Cancellare tutti i Contact ed i Lead con flag Z_DaCancellare__c = true
*                	e solo se sono stati creati dalla Web App alle 03:00 di ogni giorno
*
*	Classi di test: Test_Batch_DeleteContactLead
*
**/
global class Sched_DeleteContactLead implements Schedulable 
{    
    global void execute(SchedulableContext sc) 
    {
        Type targettype = Type.forName('Batch_DeleteContactLead');   
        if(targettype!=null) 
        {
            IScheduleDispatched obj = (IScheduleDispatched)targettype.NewInstance();
            obj.runBatch(sc);
        }
    }
    
    //Interfaccia per la schedulazione dei processi apex
    public Interface IScheduleDispatched
    {
        void runBatch(SchedulableContext sc); 
    } 
}