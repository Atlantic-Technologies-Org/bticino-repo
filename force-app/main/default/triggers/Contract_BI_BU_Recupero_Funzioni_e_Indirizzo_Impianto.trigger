/* Trigger che riporta sul Contratto i dati seguenti dell'impianto durante la creazione in bozza e all'attivazione del contratto:
 * - Indirizzo impianto - 
 * - Funzionalità impianto - solo per contratti MyHome e Sistemi Terziari
*/
trigger Contract_BI_BU_Recupero_Funzioni_e_Indirizzo_Impianto on Contract (before insert,before update) {

    //09/06/2014:ABorsani:aggiunto controllo per consentire l'esecuzione dal portale e-Commerce
    if ( TriggerUtilities.isDisableForUser() == false || UserPermission__c.getInstance().Z_BypassDisattivaTrigger__c) {

        Contract c = Trigger.New[0];
        
        List<Asset> impList = [Select Id, Name, /* Z_Tipo_Impianto_Descr__c, R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto */ Z_Indirizzo_Impianto__c, Z_CAP_Impianto__c,
                     Z_Localita_Impianto__c, Z_Provincia_Impianto__c, Z_Flag_Installatore_Titolare__c, AccountId,
                     Z_Flag_Titolare_Cliente_Finale__c, Z_Cliente_Finale__c, Z_Cognome_Cliente_Finale__c,
                     Z_Nome_Cliente_Finale__c, Z_Nazione_Impianto__c
                     From Asset 
                     Where Id = :c.Z_Impianto__c];

        if (impList.isEmpty()) {
            return;
        }

        Asset imp = impList.get(0);
    
        system.debug('$$$ imp '+imp);
        
        // INSERIMENTO
        if(trigger.isInsert) {

            // Riporto sul Contratto Località, Indirizzo, CAP e Provincia dell'Impianto associato
            if(imp.Z_Localita_Impianto__c != null)
                c.Z_Localita_Impianto__c = imp.Z_Localita_Impianto__c;
            if(imp.Z_Indirizzo_Impianto__c != null)
                c.Z_Indirizzo_Impianto__c  = imp.Z_Indirizzo_Impianto__c;
            if(imp.Z_Provincia_Impianto__c != null)
                c.Z_Provincia_Impianto__c = imp.Z_Provincia_Impianto__c.toUpperCase();
            if(imp.Z_CAP_Impianto__c != null)
                c.Z_CAP_Impianto__c = imp.Z_CAP_Impianto__c;
            if(imp.Z_Nazione_Impianto__c != null)
                c.Z_Nazione_Impianto__c = imp.Z_Nazione_Impianto__c;
        
            // Solo se Contratti MyHome o Sistemi Terziari riporto le Funzioni Impianto selezionate
            ////if(c.Z_Tipologia__c!=null && (c.Z_Tipologia__c.contains('MH') || c.Z_Tipologia__c.contains('ST'))) {

                List<Z_MH_Funzioni_Impianti__c> lFunzMHsel = new List<Z_MH_Funzioni_Impianti__c>();
                lFunzMHsel = [Select Z_Funzione__c, Z_Asset__c, Z_Tipo_Impianto__c From Z_MH_Funzioni_Impianti__c Where Z_Asset__c = :imp.Id];
                if(!lFunzMHsel.isEmpty()) {
                    List<String> idFunzSel = new List<String>();
                    for(Z_MH_Funzioni_Impianti__c f :lFunzMHsel) {
                        idFunzSel.add(f.Z_Funzione__c);
                        /*
                        if(c.Z_Tipologia__c.contains('MH') && f.Z_Tipo_Impianto__c == 'MH') {
                            idFunzSel.add(f.Z_Funzione__c);
                        }
                        if(c.Z_Tipologia__c.contains('ST') && f.Z_Tipo_Impianto__c == 'ST') {
                            idFunzSel.add(f.Z_Funzione__c);
                        }
                        */
                    }
                    List<Z_MH_Funzionalit__c> lFunzMH = new List<Z_MH_Funzionalit__c>();    
                    lFunzMH = [Select Z_Codice__c, Id From Z_MH_Funzionalit__c Where Id IN :idFunzSel];
                    
                    String funzInstallate;                    
                    for(Z_MH_Funzionalit__c fu :lFunzMH) {
                        if(fu.Z_Codice__c == '1')
                            if(funzInstallate != null) {
                                funzInstallate += '; Antifurto';
                            } else
                                funzInstallate = 'Antifurto';
                        if(fu.Z_Codice__c == '2') 
                            if(funzInstallate != null) {
                                funzInstallate += '; Automazione';
                            } else
                                funzInstallate = 'Automazione';
                        if(fu.Z_Codice__c == '3') 
                            if(funzInstallate != null) {
                                funzInstallate += '; Carichi Elettrici';
                            } else
                                funzInstallate = 'Carichi Elettrici';
                        if(fu.Z_Codice__c == '4') 
                            if(funzInstallate != null) {
                                funzInstallate += '; Diffusione Sonora';
                            } else
                                funzInstallate = 'Diffusione Sonora';
                        if(fu.Z_Codice__c == '5') 
                            if(funzInstallate != null) {
                                funzInstallate += '; Luci';
                            } else
                                funzInstallate = 'Luci';
                        if(fu.Z_Codice__c == '6') 
                            if(funzInstallate != null) {
                                funzInstallate += '; Riarmo Differenziale';
                            } else
                                funzInstallate = 'Riarmo Differenziale';
                        if(fu.Z_Codice__c == '7') 
                            if(funzInstallate != null) {
                                funzInstallate += '; Scenari';
                            } else
                                funzInstallate = 'Scenari';
                        if(fu.Z_Codice__c == '8') 
                            if(funzInstallate != null) {
                                funzInstallate += '; Segreteria Videocitofonica';
                            } else
                                funzInstallate = 'Segreteria Videocitofonica';
                        if(fu.Z_Codice__c == '9') 
                            if(funzInstallate != null) {
                                funzInstallate += '; Termoregolazione';
                            } else
                                funzInstallate = 'Termoregolazione';
                        if(fu.Z_Codice__c == '10') 
                            if(funzInstallate != null) {
                                funzInstallate += '; Videocontrollo';
                            } else
                                funzInstallate = 'Videocontrollo';
                        if(fu.Z_Codice__c == '11') 
                            if(funzInstallate != null) {
                                funzInstallate += '; Dispositivi d\'Interfaccia con l\'esterno';
                            } else
                                funzInstallate = 'Dispositivi d\'Interfaccia con l\'esterno';
                        if(fu.Z_Codice__c == '12') 
                            if(funzInstallate != null) {
                                funzInstallate += '; Gestione Energia';
                            } else
                                funzInstallate = 'Gestione Energia';
                        if(fu.Z_Codice__c == '13') 
                            if(funzInstallate != null) {
                                funzInstallate += '; Passepartout';
                            } else
                                funzInstallate = 'Passepartout';
                        if(fu.Z_Codice__c == '14') 
                            if(funzInstallate != null) {
                                funzInstallate += '; Lighting Management';
                            } else
                                funzInstallate = 'Lighting Management';
                        if(fu.Z_Codice__c == '15') 
                            if(funzInstallate != null) {
                                funzInstallate += '; Sistema Alberghiero';
                            } else
                                funzInstallate = 'Sistema Alberghiero';
                        if(fu.Z_Codice__c == '16') 
                            if(funzInstallate != null) {
                                funzInstallate += '; Segnalazione Luminosa Ospedaliera';
                            } else
                                funzInstallate = 'Segnalazione Luminosa Ospedaliera';
                        if(fu.Z_Codice__c == '17') 
                            if(funzInstallate != null) {
                                funzInstallate += '; Testaletto';
                            } else
                                funzInstallate = 'Testaletto';
                        if(fu.Z_Codice__c == '18') 
                            if(funzInstallate != null) {
                                funzInstallate += '; Easyway';
                            } else
                                funzInstallate = 'Easyway';
                        if(fu.Z_Codice__c == '19') 
                            if(funzInstallate != null) {
                                funzInstallate += '; Controllo Accessi';
                            } else
                                funzInstallate = 'Controllo Accessi';
                        if(fu.Z_Codice__c == '20') 
                            if(funzInstallate != null) {
                                funzInstallate += '; Integrazioni MH-Vantage-Terze parti';
                            } else
                                funzInstallate = 'Integrazioni MH-Vantage-Terze parti';
                        if(fu.Z_Codice__c == '21') 
                            if(funzInstallate != null) {
                                funzInstallate += '; Sistema Wi-Fi';
                            } else
                                funzInstallate = 'Sistema Wi-Fi';
                        if(fu.Z_Codice__c == '22') 
                            if(funzInstallate != null) {
                                funzInstallate += '; Nuova TVCC IP';
                            } else
                                funzInstallate = 'Nuova TVCC IP';
                        if(fu.Z_Codice__c == '23') 
                            if(funzInstallate != null) {
                                funzInstallate += '; Videocitofonia IP';
                            } else
                                funzInstallate = 'Videocitofonia IP';
                        c.Z_Funzioni_Impianto_Installate__c = funzInstallate;
                    }    
                }
            ////}
        
        } else {
        
            Contract c_old = Trigger.Old[0];
        
            // MODIFICA in stato BOZZA e/o solo in ATTIVAZIONE
            if(c_old.Status == 'Bozza') {

                // Riporto sul Contratto Località, Indirizzo, CAP e Provincia dell'Impianto associato
                if(imp.Z_Localita_Impianto__c != null)
                    c.Z_Localita_Impianto__c = imp.Z_Localita_Impianto__c;
                if(imp.Z_Indirizzo_Impianto__c != null)
                    c.Z_Indirizzo_Impianto__c  = imp.Z_Indirizzo_Impianto__c;
                if(imp.Z_Provincia_Impianto__c != null)
                    c.Z_Provincia_Impianto__c = imp.Z_Provincia_Impianto__c.toUpperCase();
                if(imp.Z_CAP_Impianto__c != null)
                    c.Z_CAP_Impianto__c = imp.Z_CAP_Impianto__c;
                if(imp.Z_Nazione_Impianto__c != null)
                    c.Z_Nazione_Impianto__c = imp.Z_Nazione_Impianto__c;
            
                // Solo se Contratti MyHome riporto le Funzioni Impianto selezionate
                ////if(c.Z_Tipologia__c!=null && c.Z_Tipologia__c.contains('MH') || c.Z_Tipologia__c.contains('ST')) { R.S. - 20151230 Eliminazione Tipologia Contratto

                    List<Z_MH_Funzioni_Impianti__c> lFunzMHsel = new List<Z_MH_Funzioni_Impianti__c>();
                    lFunzMHsel = [Select Z_Funzione__c, Z_Asset__c, Z_Tipo_Impianto__c From Z_MH_Funzioni_Impianti__c Where Z_Asset__c = :imp.Id];
                    if(!lFunzMHsel.isEmpty()) {
                        List<String> idFunzSel = new List<String>();
                        for(Z_MH_Funzioni_Impianti__c f :lFunzMHsel) {
                            idFunzSel.add(f.Z_Funzione__c); // R.S. - 20151230 Eliminazione Tipologia Contratto
                            /* INIZIO - R.S. - 20151230 Eliminazione Tipologia Contratto
                            if(c.Z_Tipologia__c.contains('MH') && f.Z_Tipo_Impianto__c == 'MH') {
                                idFunzSel.add(f.Z_Funzione__c);
                            }
                            if(c.Z_Tipologia__c.contains('ST') && f.Z_Tipo_Impianto__c == 'ST') {
                                idFunzSel.add(f.Z_Funzione__c);
                            }
                            FINE - R.S. - 20151230 Eliminazione Tipologia Contratto */    
                        }    
                        List<Z_MH_Funzionalit__c> lFunzMH = new List<Z_MH_Funzionalit__c>();    
                        lFunzMH = [Select Z_Codice__c, Id From Z_MH_Funzionalit__c Where Id IN :idFunzSel];
                        String funzInstallate;
                        for(Z_MH_Funzionalit__c fu :lFunzMH) {
                            if(fu.Z_Codice__c == '1')
                                if(funzInstallate != null) {
                                    funzInstallate += '; Antifurto';
                                } else
                                    funzInstallate = 'Antifurto';
                            if(fu.Z_Codice__c == '2') 
                                if(funzInstallate != null) {
                                    funzInstallate += '; Automazione';
                                } else
                                    funzInstallate = 'Automazione';
                            if(fu.Z_Codice__c == '3') 
                                if(funzInstallate != null) {
                                    funzInstallate += '; Carichi Elettrici';
                                } else
                                    funzInstallate = 'Carichi Elettrici';
                            if(fu.Z_Codice__c == '4') 
                                if(funzInstallate != null) {
                                    funzInstallate += '; Diffusione Sonora';
                                } else
                                    funzInstallate = 'Diffusione Sonora';
                            if(fu.Z_Codice__c == '5') 
                                if(funzInstallate != null) {
                                    funzInstallate += '; Luci';
                                } else
                                    funzInstallate = 'Luci';
                            if(fu.Z_Codice__c == '6') 
                                if(funzInstallate != null) {
                                    funzInstallate += '; Riarmo Differenziale';
                                } else
                                    funzInstallate = 'Riarmo Differenziale';
                            if(fu.Z_Codice__c == '7') 
                                if(funzInstallate != null) {
                                    funzInstallate += '; Scenari';
                                } else
                                    funzInstallate = 'Scenari';
                            if(fu.Z_Codice__c == '8') 
                                if(funzInstallate != null) {
                                    funzInstallate += '; Segreteria Videocitofonica';
                                } else
                                    funzInstallate = 'Segreteria Videocitofonica';
                            if(fu.Z_Codice__c == '9') 
                                if(funzInstallate != null) {
                                    funzInstallate += '; Termoregolazione';
                                } else
                                    funzInstallate = 'Termoregolazione';
                            if(fu.Z_Codice__c == '10') 
                                if(funzInstallate != null) {
                                    funzInstallate += '; Videocontrollo';
                                } else
                                    funzInstallate = 'Videocontrollo';
                            if(fu.Z_Codice__c == '11') 
                                if(funzInstallate != null) {
                                    funzInstallate += '; Dispositivi d\'Interfaccia con l\'esterno';
                                } else
                                    funzInstallate = 'Dispositivi d\'Interfaccia con l\'esterno';
                            if(fu.Z_Codice__c == '12') 
                                if(funzInstallate != null) {
                                    funzInstallate += '; Gestione Energia';
                                } else
                                    funzInstallate = 'Gestione Energia';
                            if(fu.Z_Codice__c == '13') 
                                if(funzInstallate != null) {
                                    funzInstallate += '; Passepartout';
                                } else
                                    funzInstallate = 'Passepartout';                                    
                            if(fu.Z_Codice__c == '14') 
                                if(funzInstallate != null) {
                                    funzInstallate += '; Lighting Management';
                                } else
                                    funzInstallate = 'Lighting Management';
                            if(fu.Z_Codice__c == '15') 
                                if(funzInstallate != null) {
                                    funzInstallate += '; Sistema Alberghiero';
                                } else
                                    funzInstallate = 'Sistema Alberghiero';
                            if(fu.Z_Codice__c == '16') 
                                if(funzInstallate != null) {
                                    funzInstallate += '; Segnalazione Luminosa Ospedaliera';
                                } else
                                    funzInstallate = 'Segnalazione Luminosa Ospedaliera';
                            if(fu.Z_Codice__c == '17') 
                                if(funzInstallate != null) {
                                    funzInstallate += '; Testaletto';
                                } else
                                    funzInstallate = 'Testaletto';
                            if(fu.Z_Codice__c == '18') 
                                if(funzInstallate != null) {
                                    funzInstallate += '; Easyway';
                                } else
                                    funzInstallate = 'Easyway';
                            if(fu.Z_Codice__c == '19') 
                                if(funzInstallate != null) {
                                    funzInstallate += '; Controllo Accessi';
                                } else
                                    funzInstallate = 'Controllo Accessi';
                            if(fu.Z_Codice__c == '20') 
                                if(funzInstallate != null) {
                                    funzInstallate += '; Integrazioni MH-Vantage-Terze parti';
                                } else
                                    funzInstallate = 'Integrazioni MH-Vantage-Terze parti';
                            if(fu.Z_Codice__c == '21') 
                                if(funzInstallate != null) {
                                    funzInstallate += '; Sistema Wi-Fi';
                                } else
                                    funzInstallate = 'Sistema Wi-Fi';
                            if(fu.Z_Codice__c == '22') 
                                if(funzInstallate != null) {
                                    funzInstallate += '; Nuova TVCC IP';
                                } else
                                    funzInstallate = 'Nuova TVCC IP';
                            if(fu.Z_Codice__c == '23') 
                                if(funzInstallate != null) {
                                    funzInstallate += '; Videocitofonia IP';
                                } else
                                    funzInstallate = 'Videocitofonia IP';
                            c.Z_Funzioni_Impianto_Installate__c = funzInstallate;
                        }    
                    }               
                ////} R.S. - 20151230 Eliminazione Tipologia Contratto
            }
        }
     }
}