/*
 * PE-2.1: modulo de lista generica con dos implementaciones y un iterador.
 *
 * Archivo de partida. Guardalo como ListaModular.java y completa los lugares
 * marcados con TODO. La interfaz Lista ya esta escrita: no la cambies.
 *
 * Contrato de Lista (las posiciones empiezan en 0):
 *   - insertar acepta posiciones de 0 a tamanio().
 *   - obtener y eliminar aceptan posiciones de 0 a tamanio() - 1.
 *   - Una posicion fuera de esos rangos lanza IndexOutOfBoundsException.
 *
 * Todas las clases estan en este archivo; en la actividad TA-2.1 otras clases
 * de la misma carpeta las usaran. No agregues "public" a ninguna.
 */
import java.util.Arrays;
import java.util.Iterator;
import java.util.NoSuchElementException;

// Una interfaz declara QUE se puede hacer, sin decir COMO.
// <T> es el tipo de los elementos; extends Iterable<T> permite usar un for-each.
interface Lista<T> extends Iterable<T> {
    void agregar(T elemento);                 // agrega al final
    void insertar(int posicion, T elemento);  // inserta y desplaza los siguientes
    T obtener(int posicion);                  // devuelve el de esa posicion
    T eliminar(int posicion);                 // quita y devuelve el de esa posicion
    int tamanio();                            // cuantos elementos hay
    Iterator<T> iterator();                   // entrega un iterador, de la posicion 0 al final
}

// ---------- Implementacion con arreglo ----------

// El iterador recuerda en que posicion del arreglo va.
class IteradorArreglo<T> implements Iterator<T> {
    private final Object[] datos;  // el arreglo de la lista
    private final int n;           // cuantas posiciones estan ocupadas
    private int i = 0;             // la posicion que entregara la proxima llamada a next()

    IteradorArreglo(Object[] datos, int n) {
        this.datos = datos;
        this.n = n;
    }

    public boolean hasNext() {
        // TODO: hay mas elementos mientras el indice i sea menor que n.
        throw new UnsupportedOperationException("TODO");
    }

    @SuppressWarnings("unchecked")
    public T next() {
        // TODO: si no hay mas elementos, lanza NoSuchElementException.
        // Si hay, guarda datos[i], avanza i y devuelve el dato guardado.
        throw new UnsupportedOperationException("TODO");
    }
}

class ListaArreglo<T> implements Lista<T> {
    // Los datos viven en un arreglo; n es cuantas posiciones estan ocupadas.
    private Object[] datos = new Object[4];
    private int n = 0;

    // Ya esta escrito: si el arreglo esta lleno, crea otro del doble de tamano
    // y copia los datos. Llamalo antes de colocar un elemento nuevo.
    private void crecer() {
        if (n == datos.length) {
            datos = Arrays.copyOf(datos, n * 2);
        }
    }

    public void agregar(T elemento) {
        // TODO
        throw new UnsupportedOperationException("TODO");
    }

    public void insertar(int posicion, T elemento) {
        // TODO: valida la posicion, llama a crecer(), desplaza a la derecha
        // los elementos desde posicion y coloca el nuevo.
        throw new UnsupportedOperationException("TODO");
    }

    @SuppressWarnings("unchecked")
    public T obtener(int posicion) {
        // TODO: valida la posicion y devuelve (T) datos[posicion].
        throw new UnsupportedOperationException("TODO");
    }

    @SuppressWarnings("unchecked")
    public T eliminar(int posicion) {
        // TODO: valida, guarda el elemento, desplaza a la izquierda y baja n.
        throw new UnsupportedOperationException("TODO");
    }

    public int tamanio() {
        // TODO
        throw new UnsupportedOperationException("TODO");
    }

    public Iterator<T> iterator() {
        // TODO: devuelve un IteradorArreglo con los datos y n.
        throw new UnsupportedOperationException("TODO");
    }
}

// ---------- Implementacion con nodos enlazados ----------

// Un nodo guarda un dato y la referencia al nodo siguiente.
class Nodo<T> {
    T dato;
    Nodo<T> siguiente;  // null en el ultimo nodo

    Nodo(T dato, Nodo<T> siguiente) {
        this.dato = dato;
        this.siguiente = siguiente;
    }
}

// El iterador recuerda en que nodo va.
class IteradorEnlazado<T> implements Iterator<T> {
    private Nodo<T> actual;  // el nodo cuyo dato entregara la proxima llamada a next()

    IteradorEnlazado(Nodo<T> primero) {
        this.actual = primero;  // empieza en el primer nodo
    }

    public boolean hasNext() {
        // TODO: hay mas elementos mientras actual no sea null.
        throw new UnsupportedOperationException("TODO");
    }

    public T next() {
        // TODO: si actual es null, lanza NoSuchElementException.
        // Si no, guarda el dato de actual, avanza actual y devuelve el dato.
        throw new UnsupportedOperationException("TODO");
    }
}

class ListaEnlazada<T> implements Lista<T> {
    private Nodo<T> primero = null;  // el primer nodo; null si la lista esta vacia
    private int n = 0;               // cuantos nodos hay

    private Nodo<T> nodoEn(int posicion) {
        // TODO: avanza desde primero hasta el nodo de la posicion y devuelvelo.
        throw new UnsupportedOperationException("TODO");
    }

    public void agregar(T elemento) {
        // TODO
        throw new UnsupportedOperationException("TODO");
    }

    public void insertar(int posicion, T elemento) {
        // TODO: valida; si posicion es 0 crea el nodo al inicio; si no, llega
        // al nodo anterior con nodoEn y cambia dos referencias.
        throw new UnsupportedOperationException("TODO");
    }

    public T obtener(int posicion) {
        // TODO
        throw new UnsupportedOperationException("TODO");
    }

    public T eliminar(int posicion) {
        // TODO: valida; quita el nodo cambiando una referencia y baja n.
        throw new UnsupportedOperationException("TODO");
    }

    public int tamanio() {
        // TODO
        throw new UnsupportedOperationException("TODO");
    }

    public Iterator<T> iterator() {
        // TODO: devuelve un IteradorEnlazado que empieza en primero.
        throw new UnsupportedOperationException("TODO");
    }
}

// ---------- Demostracion: recibe CUALQUIER Lista ----------

class ListaModular {
    static void demostracion(Lista<String> lista) {
        // TODO: agrega tres canciones, inserta una al inicio, elimina una
        // y recorre la lista con un for-each, imprimiendo cada elemento.
        // Este metodo no debe saber si recibe una ListaArreglo o una ListaEnlazada.
        throw new UnsupportedOperationException("TODO");
    }

    public static void main(String[] args) {
        System.out.println("--- ListaArreglo ---");
        demostracion(new ListaArreglo<>());
        System.out.println("--- ListaEnlazada ---");
        demostracion(new ListaEnlazada<>());
    }
}
