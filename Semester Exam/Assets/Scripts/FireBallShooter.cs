using UnityEngine;
using UnityEngine.InputSystem;

public class FireballShooter : MonoBehaviour
{
    public Camera playerCamera;
    public GameObject fireballPrefab;

    public float fireballSpeed = 20f;
    public float fireRate = 0.5f;
    public float spawnDistance = 1f;

    private float nextFireTime;

    void Update()
    {
        if (Mouse.current != null &&
            Mouse.current.leftButton.isPressed &&
            Time.time >= nextFireTime)
        {
            ShootFireball();
            nextFireTime = Time.time + fireRate;
        }
    }

    void ShootFireball()
    {
        if (playerCamera == null || fireballPrefab == null)
            return;

        Ray ray = playerCamera.ViewportPointToRay(
            new Vector3(0.5f, 0.5f, 0f)
        );

        Vector3 targetPoint = ray.GetPoint(100f);

        if (Physics.Raycast(ray, out RaycastHit hit, 100f))
        {
            targetPoint = hit.point;
        }

        Vector3 direction =
            (targetPoint - playerCamera.transform.position).normalized;

        Vector3 spawnPosition =
            playerCamera.transform.position + direction * spawnDistance;

        GameObject fireball = Instantiate(
            fireballPrefab,
            spawnPosition,
            Quaternion.LookRotation(direction)
        );

        Rigidbody rb = fireball.GetComponent<Rigidbody>();

        if (rb != null)
        {
            rb.linearVelocity = direction * fireballSpeed;
        }
    }
}