/*
 * Controlla che il campo auto di riferimento sia adeguata al profilo utente
 *
 * NOTA: nel codice del trigger ci sono cablati due ID utenti che hanno una condizione particolare
 *       di rimborso cioè hanno una funzione aziendale da FTC ma il rimborso è da RM.
 *       Questa situazione è conosciuta dalla DRU.
 *       Gli utenti sono PAOLO MICHELETTO (ID = 005200000019OLF)e SAVERIO CREMONINI(ID = 005200000019OLD)
 *       Per questi ID il test di congruenza tra funzione aziendale e auto di riferimento non viene eseguito
 *
 *ULTIMA MODIFICA: Roberto - 08/04/2013 - Modificato per eliminare controllo su Id di MICHELETTO
 *                                         Inserito Controllo Tipo Auto != "SCHEDA Carburante"
 *
 */

 trigger User_BI_BU_Verifica_Associazione_Auto_Profilo on User (before insert, before update) {
   if ( TriggerUtilities.isDisableForUser() == false && !VariabiliStatiche.stopVerificaAssociazioneAutoProf) {

        boolean err = false;
        string Cremonini_Id  = '005200000019OLD';
        /* string Micheletto_Id = '005200000019OLF'; */
        string Forconi_Id = '005200000019ODR';

        User u = Trigger.New[0];

        /* Viene eseguito per tutti gli utenti a meno di Micheletto e Cremonini */
        /* if(u.id != Cremonini_id && u.id != Micheletto_Id && u.id != Forconi_id ) { */

        //20180724 - ftrapani - bypasso controlli se flag Z_SkipRegolaVeicolo__c è true
        if(u.id != Cremonini_Id && u.id != Forconi_Id && !u.Z_SkipRegolaVeicolo__c){
        /* Procedo solo se l'utente ha un ruolo e se tipo auto diverso da SCHEDA CARBURANTE */

            if(u.Z_Tipo_Auto__c != 'Scheda Carburante'){
                if(u.UserRoleId != null){

                    /* Recupero il nome del ruolo */
                    String nameRuolo = [Select Name from Userrole where Id = :u.UserRoleId limit 1].Name;

                    /* Recupero Auto di Riferimento */
                    String autoRiferimeto = u.Z_Auto_Riferimento__c;

                    /* Se ruolo FTC, l'auto di riferimento deve contenere la scritta (FTC)*/
                    if (nameRuolo.startsWith(Cost.FTC_STARTS_WITH) ){
                          if  (! u.Z_Auto_Riferimento__c.Contains(Cost.FTC_STARTS_WITH.substring(1,3))){
                              err = true;
                          }
                        }
                    /* Se ruolo FTC, l'auto di riferimento deve contenere la scritta (COORD)  */
                    if (nameRuolo.startsWith(Cost.COO_STARTS_WITH)){
                            if (! u.Z_Auto_Riferimento__c.Contains(Cost.COO_STARTS_WITH.substring(1,3))){
                                err = true;
                            }
                        }

                    /* Se ruolo RVV/RVM, l'auto di riferimento deve contenere la scritta (RM)   */
                    //15/06/18 EScudo, changed RM_STARTS_WITH with RvM_STARTS_WITH for new role hierarchy
                    //if (nameRuolo.startsWith(Cost.RM_STARTS_WITH)){
                    if (nameRuolo.startsWith(Cost.RV_STARTS_WITH)){
                        if (!u.Z_Auto_Riferimento__c.Contains(Cost.RM_STARTS_WITH.substring(1,2))){
                            err = true;
                        }
                    }

                    if ( err ) {
                        u.addError('Il tipo di auto di riferimento non è compatibile con il ruolo utente:');
                    }
                }
            }
        }
    }
}