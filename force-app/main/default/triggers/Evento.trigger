/*Classe di Test:   TEST_Evento*/
trigger Evento on Event (before insert, after insert, before update, after update) {

    EventoHandler eventoHandler = new EventoHandler();
    if(Trigger.isBefore){

        if(Trigger.isInsert){
            system.debug('BOBH2O: Trigger IsBefore/Insert');
            eventoHandler.updateIndirizzo(Trigger.new,true);
            eventoHandler.clienteNonAttivo(Trigger.new);
        }

        if(Trigger.isUpdate){
            system.debug('BOBH2O: Trigger IsUpdate/Insert');
            eventoHandler.updateIndirizzo(Trigger.new,false);
        }
    }
}