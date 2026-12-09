
using UnityEngine;

public class Interact : MonoBehaviour
{
    public GameObject interactObject;
    public GameObject interactPrompt;

    private bool canInteract = false;

    void Start()
    {
        interactPrompt.SetActive(false);
    }

    void Update()
    {
        if (canInteract && Input.GetKeyDown(KeyCode.E))
        {
            DoInteract();
        }
    }

    void OnTriggerEnter(Collider other)
    {
        if (other.CompareTag("Player"))
        {
            canInteract = true;
            interactPrompt.SetActive(true);
        }
    }

    void OnTriggerExit(Collider other)
    {
        if (other.CompareTag("Player"))
        {
            canInteract = false;
            interactPrompt.SetActive(false);
        }
    }

    void DoInteract()
    {
        Debug.Log("Interacted!");

        interactPrompt.SetActive(false);

        if (interactObject != null)
        {
            interactObject.SetActive(true);
        }
    }
}
