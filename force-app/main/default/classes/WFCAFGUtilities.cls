global class WFCAFGUtilities
{
    // Questa variabile serve limitare il numero di trigger innsescati dall'aggiornamento ...
    // ... di elementi di account eseguiti nel trigger fi gestione della modifica foreground
    public static Boolean stop = false;
    
/*
 *   setStop è il metodo che imposta il valore della variabile statica "stop"
 *
 *   @param Boolean b: il valore usato per impostare "stop"
 */
    webservice static void setStop(Boolean b)
    {        
        stop = b;
    }
}