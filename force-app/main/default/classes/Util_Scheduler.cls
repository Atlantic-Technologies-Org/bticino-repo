/**
*	Autore:			Andrea Borsani
*	Data creazione: 08/01/2014
*	Descrizione:	Contiene metodi di utilità relativi alla schedulazione
*
**/
public class Util_Scheduler {

	//Metodo utilizzato per avviare la classe schedulata in un determinato momento nel futuro
	public static String GetSchedExpression(Datetime dt) {
        return ('' + dt.second() + ' ' + dt.minute() + ' ' + dt.hour() + ' ' + dt.day() + ' ' + dt.month() + ' ? ' + dt.year());
    }
}