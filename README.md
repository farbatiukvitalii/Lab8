#include "Shader.h"

#include <glad/gl.h>
#include <GLFW/glfw3.h>

#include <glm/glm.hpp>
#include <glm/gtc/matrix_transform.hpp>

#include <algorithm>
#include <iostream>
#include <stdexcept>
#include <string>

namespace {

constexpr int kWindowWidth = 900;
constexpr int kWindowHeight = 600;

float gIntensity = 1.0f;

void framebufferSizeCallback(GLFWwindow*, int width, int height) {
    glViewport(0, 0, width, height);
}

void processInput(GLFWwindow* window) {
    if (glfwGetKey(window, GLFW_KEY_ESCAPE) == GLFW_PRESS) {
        glfwSetWindowShouldClose(window, GLFW_TRUE);
    }

    if (glfwGetKey(window, GLFW_KEY_UP) == GLFW_PRESS) {
        gIntensity = std::min(1.5f, gIntensity + 0.01f);
    }

    if (glfwGetKey(window, GLFW_KEY_DOWN) == GLFW_PRESS) {
        gIntensity = std::max(0.1f, gIntensity - 0.01f);
    }
}

}

int main() {
    if (!glfwInit()) {
        std::cerr << "Failed to initialize GLFW.\n";
        return 1;
    }

    glfwWindowHint(GLFW_CONTEXT_VERSION_MAJOR, 3);
    glfwWindowHint(GLFW_CONTEXT_VERSION_MINOR, 3);
    glfwWindowHint(GLFW_OPENGL_PROFILE, GLFW_OPENGL_CORE_PROFILE);
#ifdef __APPLE__
    glfwWindowHint(GLFW_OPENGL_FORWARD_COMPAT, GLFW_TRUE);
#endif

    GLFWwindow* window = glfwCreateWindow(kWindowWidth, kWindowHeight, "GLSL Laboratory", nullptr, nullptr);
    if (!window) {
        std::cerr << "Failed to create GLFW window.\n";
        glfwTerminate();
        return 1;
    }

    glfwMakeContextCurrent(window);
    glfwSetFramebufferSizeCallback(window, framebufferSizeCallback);
    glfwSwapInterval(1);

    const int version = gladLoadGL(glfwGetProcAddress);
    if (version == 0) {
        std::cerr << "Failed to load OpenGL functions with GLAD.\n";
        glfwDestroyWindow(window);
        glfwTerminate();
        return 1;
    }

    std::cout << "OpenGL: " << glGetString(GL_VERSION) << '\n';
    std::cout << "Controls: Up/Down - intensity, Esc - exit.\n";

    const float vertices[] = {
        // position            // color
        -0.65f, -0.50f, 0.0f,  1.0f, 0.2f, 0.2f,
         0.65f, -0.50f, 0.0f,  0.2f, 1.0f, 0.3f,
         0.00f,  0.65f, 0.0f,  0.2f, 0.4f, 1.0f,
    };

    unsigned int vao = 0;
    unsigned int vbo = 0;

    glGenVertexArrays(1, &vao);
    glGenBuffers(1, &vbo);

    glBindVertexArray(vao);
    glBindBuffer(GL_ARRAY_BUFFER, vbo);
    glBufferData(GL_ARRAY_BUFFER, sizeof(vertices), vertices, GL_STATIC_DRAW);

    glVertexAttribPointer(0, 3, GL_FLOAT, GL_FALSE, 6 * sizeof(float), reinterpret_cast<void*>(0));
    glEnableVertexAttribArray(0);

    glVertexAttribPointer(1, 3, GL_FLOAT, GL_FALSE, 6 * sizeof(float), reinterpret_cast<void*>(3 * sizeof(float)));
    glEnableVertexAttribArray(1);

    glBindBuffer(GL_ARRAY_BUFFER, 0);
    glBindVertexArray(0);

    const std::string shaderDirectory = GLSL_LAB_SHADER_DIR;

    try {
        Shader shader(shaderDirectory + "/triangle.vert", shaderDirectory + "/triangle.frag");

        while (!glfwWindowShouldClose(window)) {
            processInput(window);

            int framebufferWidth = 1;
            int framebufferHeight = 1;
            glfwGetFramebufferSize(window, &framebufferWidth, &framebufferHeight);

            const float aspect = static_cast<float>(framebufferWidth) /
                                 static_cast<float>(std::max(framebufferHeight, 1));

            glClearColor(0.08f, 0.09f, 0.12f, 1.0f);
            glClear(GL_COLOR_BUFFER_BIT);

            const float time = static_cast<float>(glfwGetTime());

            const glm::mat4 model = glm::rotate(
                glm::mat4(1.0f),
                time * 0.55f,
                glm::vec3(0.0f, 0.0f, 1.0f));

            const glm::mat4 view = glm::translate(
                glm::mat4(1.0f),
                glm::vec3(0.0f, 0.0f, -2.5f));

            const glm::mat4 projection = glm::perspective(
                glm::radians(45.0f),
                aspect,
                0.1f,
                100.0f);

            shader.use();
            shader.setFloat("uTime", time);
            shader.setFloat("uIntensity", gIntensity);
            shader.setMat4("model", model);
            shader.setMat4("view", view);
            shader.setMat4("projection", projection);

            glBindVertexArray(vao);
            glDrawArrays(GL_TRIANGLES, 0, 3);

            glfwSwapBuffers(window);
            glfwPollEvents();
        }
    } catch (const std::exception& ex) {
        std::cerr << ex.what() << '\n';
        glDeleteBuffers(1, &vbo);
        glDeleteVertexArrays(1, &vao);
        glfwDestroyWindow(window);
        glfwTerminate();
        return 1;
    }

    glDeleteBuffers(1, &vbo);
    glDeleteVertexArrays(1, &vao);
    glfwDestroyWindow(window);
    glfwTerminate();
    return 0;
}
